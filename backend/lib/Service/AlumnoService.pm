package Service::AlumnoService;

use strict;
use warnings;
use utf8;

use Repository::AlumnoRepository;
use Repository::CarreraRepository;

sub listar {
    my ($dbh) = @_;

    my $registros = Repository::AlumnoRepository::listar($dbh);

    my @alumnos = map {
        _formatear_alumno($_)
    } @{$registros};

    return {
        success => 1,
        status  => 200,
        data    => \@alumnos
    };
}

sub buscar_por_id {
    my ($dbh, $id) = @_;

    my $error_id = _validar_id($id);
    return $error_id if $error_id;

    my $registro = Repository::AlumnoRepository::buscar_por_id(
        $dbh,
        $id
    );

    if (!$registro) {
        return {
            success => 0,
            status  => 404,
            message => 'Alumno no encontrado'
        };
    }

    return {
        success => 1,
        status  => 200,
        data    => _formatear_alumno($registro)
    };
}

sub inscribir {
    my ($dbh, $datos) = @_;

    return _crear(
        $dbh,
        $datos,
        'Inscripción realizada correctamente'
    );
}

sub crear {
    my ($dbh, $datos) = @_;

    return _crear(
        $dbh,
        $datos,
        'Alumno creado correctamente'
    );
}

sub modificar {
    my ($dbh, $id, $datos) = @_;

    my $error_id = _validar_id($id);
    return $error_id if $error_id;

    my $existente = Repository::AlumnoRepository::buscar_por_id(
        $dbh,
        $id
    );

    if (!$existente) {
        return {
            success => 0,
            status  => 404,
            message => 'Alumno no encontrado'
        };
    }

    my $validacion = _validar_datos($dbh, $datos);
    return $validacion if !$validacion->{success};

    if (
        Repository::AlumnoRepository::existe_por_email_en_otro_alumno(
            $dbh,
            $datos->{email},
            $id
        )
    ) {
        return {
            success => 0,
            status  => 409,
            message => 'Ya existe otro alumno inscripto con ese email'
        };
    }

    my $alumno = Repository::AlumnoRepository::modificar(
        $dbh,
        $id,
        $datos
    );

    return {
        success => 1,
        status  => 200,
        message => 'Alumno modificado correctamente',
        data    => _formatear_alumno(
            $alumno,
            $validacion->{carrera}
        )
    };
}

sub eliminar {
    my ($dbh, $id) = @_;

    my $error_id = _validar_id($id);
    return $error_id if $error_id;

    my $eliminado = Repository::AlumnoRepository::eliminar(
        $dbh,
        $id
    );

    if (!$eliminado) {
        return {
            success => 0,
            status  => 404,
            message => 'Alumno no encontrado'
        };
    }

    return {
        success => 1,
        status  => 200,
        message => 'Alumno eliminado correctamente'
    };
}

sub _crear {
    my ($dbh, $datos, $mensaje) = @_;

    my $validacion = _validar_datos($dbh, $datos);
    return $validacion if !$validacion->{success};

    if (
        Repository::AlumnoRepository::existe_por_email(
            $dbh,
            $datos->{email}
        )
    ) {
        return {
            success => 0,
            status  => 409,
            message => 'El alumno ya se encuentra inscripto'
        };
    }

    my $alumno = Repository::AlumnoRepository::crear(
        $dbh,
        $datos
    );

    return {
        success => 1,
        status  => 201,
        message => $mensaje,
        data    => _formatear_alumno(
            $alumno,
            $validacion->{carrera}
        )
    };
}

sub _validar_datos {
    my ($dbh, $datos) = @_;

    if (ref $datos ne 'HASH') {
        return {
            success => 0,
            status  => 400,
            message => 'Los datos enviados no son válidos'
        };
    }

    my @campos = (
        'nombre',
        'email',
        'telefono',
        'nacionalidad',
        'carrera_id'
    );

    for my $campo (@campos) {
        if (
            !exists $datos->{$campo}
            || !defined $datos->{$campo}
            || ref $datos->{$campo}
        ) {
            return {
                success => 0,
                status  => 400,
                message => "El campo $campo es obligatorio"
            };
        }

        $datos->{$campo} =~ s/^\s+|\s+$//g;

        if ($datos->{$campo} eq '') {
            return {
                success => 0,
                status  => 400,
                message => "El campo $campo es obligatorio"
            };
        }
    }

    $datos->{email} = lc $datos->{email};

    if ($datos->{email} !~ /^[^\s\@]+\@[^\s\@]+\.[^\s\@]+$/) {
        return {
            success => 0,
            status  => 400,
            message => 'El email no tiene un formato válido'
        };
    }

    if ($datos->{telefono} !~ /^\d+$/) {
        return {
            success => 0,
            status  => 400,
            message => 'El teléfono solo puede contener números'
        };
    }

    if ($datos->{carrera_id} !~ /^\d+$/) {
        return {
            success => 0,
            status  => 400,
            message => 'La carrera seleccionada no es válida'
        };
    }

    my $carrera = Repository::CarreraRepository::buscar_por_id(
        $dbh,
        $datos->{carrera_id}
    );

    if (!$carrera) {
        return {
            success => 0,
            status  => 400,
            message => 'La carrera seleccionada no existe'
        };
    }

    return {
        success => 1,
        carrera => $carrera
    };
}

sub _validar_id {
    my ($id) = @_;

    if (!defined $id || $id !~ /^\d+$/ || $id < 1) {
        return {
            success => 0,
            status  => 400,
            message => 'El identificador del alumno no es válido'
        };
    }

    return;
}

sub _formatear_alumno {
    my ($alumno, $carrera) = @_;

    $carrera ||= {
        id     => $alumno->{carrera_id},
        nombre => $alumno->{carrera_nombre}
    };

    return {
        id           => 0 + $alumno->{id},
        nombre       => $alumno->{nombre},
        email        => $alumno->{email},
        telefono     => $alumno->{telefono},
        nacionalidad => $alumno->{nacionalidad},
        carrera      => {
            id     => 0 + $carrera->{id},
            nombre => $carrera->{nombre}
        }
    };
}

1;