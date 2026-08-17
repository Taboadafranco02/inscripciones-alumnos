#!C:/xampp/perl/bin/perl.exe

use strict;
use warnings;
use FindBin;
use lib "$FindBin::Bin/../../lib";

use JSON::PP;
use Config::Database;
use Repository::CarreraRepository;

binmode STDOUT, ':raw';

my $json = JSON::PP->new->utf8;
my $dbh;

eval {
    $dbh = Config::Database::conectar();

    my $carreras = Repository::CarreraRepository::listar($dbh);

    print "Content-Type: application/json; charset=UTF-8\r\n\r\n";

    print $json->encode({
        success => JSON::PP::true,
        data    => $carreras
    });
};

if ($@) {
    my $error = $@;

    warn $error;

    print "Status: 500 Internal Server Error\r\n";
    print "Content-Type: application/json; charset=UTF-8\r\n\r\n";

    print $json->encode({
        success => JSON::PP::false,
        message => 'Error interno del servidor'
    });
}

$dbh->disconnect if defined $dbh;