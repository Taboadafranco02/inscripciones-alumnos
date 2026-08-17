package Repository::AlumnoRepository;

use strict;
use warnings;

sub listar {
    my ($dbh) = @_;

    my $sql = q{
        SELECT
            a.id,
            a.nombre,
            a.email,
            a.telefono,
            a.nacionalidad,
            c.id AS carrera_id,
            c.nombre AS carrera_nombre
        FROM alumnos a
        INNER JOIN carreras c
            ON c.id = a.carrera_id
        ORDER BY a.nombre, a.id
    };

    return $dbh->selectall_arrayref(
        $sql,
        { Slice => {} }
    );
}

sub buscar_por_id {
    my ($dbh, $id) = @_;

    my $sql = q{
        SELECT
            a.id,
            a.nombre,
            a.email,
            a.telefono,
            a.nacionalidad,
            c.id AS carrera_id,
            c.nombre AS carrera_nombre
        FROM alumnos a
        INNER JOIN carreras c
            ON c.id = a.carrera_id
        WHERE a.id = ?
    };

    return $dbh->selectrow_hashref(
        $sql,
        undef,
        $id
    );
}

sub existe_por_email {
    my ($dbh, $email) = @_;

    my ($existe) = $dbh->selectrow_array(
        q{
            SELECT EXISTS (
                SELECT 1
                FROM alumnos
                WHERE LOWER(TRIM(email)) = LOWER(TRIM(?))
            )
        },
        undef,
        $email
    );

    return $existe ? 1 : 0;
}

sub existe_por_email_en_otro_alumno {
    my ($dbh, $email, $id) = @_;

    my ($existe) = $dbh->selectrow_array(
        q{
            SELECT EXISTS (
                SELECT 1
                FROM alumnos
                WHERE LOWER(TRIM(email)) = LOWER(TRIM(?))
                  AND id <> ?
            )
        },
        undef,
        $email,
        $id
    );

    return $existe ? 1 : 0;
}

sub crear {
    my ($dbh, $alumno) = @_;

    my $sql = q{
        INSERT INTO alumnos (
            nombre,
            email,
            telefono,
            nacionalidad,
            carrera_id
        )
        VALUES (?, ?, ?, ?, ?)
        RETURNING
            id,
            nombre,
            email,
            telefono,
            nacionalidad,
            carrera_id
    };

    return $dbh->selectrow_hashref(
        $sql,
        undef,
        $alumno->{nombre},
        $alumno->{email},
        $alumno->{telefono},
        $alumno->{nacionalidad},
        $alumno->{carrera_id}
    );
}

sub modificar {
    my ($dbh, $id, $alumno) = @_;

    my $sql = q{
        UPDATE alumnos
        SET
            nombre = ?,
            email = ?,
            telefono = ?,
            nacionalidad = ?,
            carrera_id = ?
        WHERE id = ?
        RETURNING
            id,
            nombre,
            email,
            telefono,
            nacionalidad,
            carrera_id
    };

    return $dbh->selectrow_hashref(
        $sql,
        undef,
        $alumno->{nombre},
        $alumno->{email},
        $alumno->{telefono},
        $alumno->{nacionalidad},
        $alumno->{carrera_id},
        $id
    );
}

sub eliminar {
    my ($dbh, $id) = @_;

    return $dbh->selectrow_hashref(
        q{
            DELETE FROM alumnos
            WHERE id = ?
            RETURNING id
        },
        undef,
        $id
    );
}

1;