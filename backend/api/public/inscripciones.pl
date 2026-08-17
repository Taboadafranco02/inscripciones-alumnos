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
        201 => 'Created',
        400 => 'Bad Request',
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
    print "Content-Type: application/json; charset=UTF-8\r\n\r\n";
    print $json->encode($contenido);

    exit;
}

my $metodo = $ENV{'REQUEST_METHOD'} || '';

if ($metodo ne 'POST') {
    responder(405, {
        success => 0,
        message => 'Método HTTP no permitido'
    });
}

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

my $dbh;
my $resultado;

eval {
    $dbh = Config::Database::conectar();

    $resultado = Service::AlumnoService::inscribir(
        $dbh,
        $datos
    );
};

if ($@) {
    my $error = $@;
    my $estado_sql = $DBI::state || '';

    warn $error;

    $dbh->disconnect if defined $dbh;

    if ($estado_sql eq '23505') {
        responder(409, {
            success => 0,
            message => 'El alumno ya se encuentra inscripto'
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