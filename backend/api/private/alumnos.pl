#!C:/xampp/perl/bin/perl.exe

use strict;
use warnings;
use utf8;
use FindBin;
use lib "$FindBin::Bin/../../lib";

use DBI;
use JSON::PP;
use Config::Database;
use Service::AlumnoService;

binmode STDIN,  ':raw';
binmode STDOUT, ':raw';

my $json = JSON::PP->new->utf8;

sub responder {
    my ($status, $contenido) = @_;

    my %descripciones = (
        200 => 'OK',
        201 => 'Created',
        400 => 'Bad Request',
        404 => 'Not Found',
        405 => 'Method Not Allowed',
        409 => 'Conflict',
        415 => 'Unsupported Media Type',
        500 => 'Internal Server Error'
    );

    my $descripcion = $descripciones{$status} || '';

    $contenido->{success} = $contenido->{success}
        ? JSON::PP::true
        : JSON::PP::false;

    print "Status: $status $descripcion\r\n";

    if ($status == 405) {
        print "Allow: GET, POST, PUT, DELETE\r\n";
    }

    print "Content-Type: application/json; charset=UTF-8\r\n\r\n";
    print $json->encode($contenido);

    exit;
}

sub obtener_id {
    my $query = $ENV{'QUERY_STRING'} || '';

    for my $parametro (split /&/, $query) {
        my ($clave, $valor) = split /=/, $parametro, 2;

        if (defined $clave && $clave eq 'id') {
            return defined $valor ? $valor : '';
        }
    }

    return;
}

sub leer_json {
    my $content_type = $ENV{'CONTENT_TYPE'} || '';

    if ($content_type !~ m{^application/json\b}i) {
        responder(415, {
            success => 0,
            message => 'El contenido debe enviarse como application/json'
        });
    }

    my $content_length = $ENV{'CONTENT_LENGTH'} || 0;

    if (!$content_length) {
        responder(400, {
            success => 0,
            message => 'El cuerpo de la petición está vacío'
        });
    }

    my $body = '';
    my $bytes_leidos = read(STDIN, $body, $content_length);

    if (!defined $bytes_leidos || $bytes_leidos != $content_length) {
        responder(400, {
            success => 0,
            message => 'No se pudo leer el cuerpo de la petición'
        });
    }

    my $datos;

    eval {
        $datos = $json->decode($body);
    };

    if ($@ || ref $datos ne 'HASH') {
        responder(400, {
            success => 0,
            message => 'El JSON enviado no es válido'
        });
    }

    return $datos;
}

my $metodo = $ENV{'REQUEST_METHOD'} || '';
my $id     = obtener_id();
my $datos;

if ($metodo eq 'POST' || $metodo eq 'PUT') {
    $datos = leer_json();
}

if (
    $metodo ne 'GET'
    && $metodo ne 'POST'
    && $metodo ne 'PUT'
    && $metodo ne 'DELETE'
) {
    responder(405, {
        success => 0,
        message => 'Método HTTP no permitido'
    });
}

my $dbh;
my $resultado;

eval {
    $dbh = Config::Database::conectar();

    if ($metodo eq 'GET') {
        if (defined $id) {
            $resultado = Service::AlumnoService::buscar_por_id(
                $dbh,
                $id
            );
        }
        else {
            $resultado = Service::AlumnoService::listar($dbh);
        }
    }
    elsif ($metodo eq 'POST') {
        $resultado = Service::AlumnoService::crear(
            $dbh,
            $datos
        );
    }
    elsif ($metodo eq 'PUT') {
        $resultado = Service::AlumnoService::modificar(
            $dbh,
            $id,
            $datos
        );
    }
    elsif ($metodo eq 'DELETE') {
        $resultado = Service::AlumnoService::eliminar(
            $dbh,
            $id
        );
    }
};

if ($@) {
    my $error = $@;
    my $estado_sql = $DBI::state || '';

    warn $error;

    $dbh->disconnect if defined $dbh;

    if ($estado_sql eq '23505') {
        responder(409, {
            success => 0,
            message => 'Ya existe un alumno inscripto con ese email'
        });
    }

    responder(500, {
        success => 0,
        message => 'Error interno del servidor'
    });
}

$dbh->disconnect if defined $dbh;

my $status = delete $resultado->{status};

responder(
    $status,
    $resultado
);