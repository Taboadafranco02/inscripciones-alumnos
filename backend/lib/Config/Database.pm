package Config::Database;

use strict;
use warnings;
use DBI;

sub conectar {
    my $password = $ENV{'INSCRIPCIONES_DB_PASSWORD'};

    die 'Falta configurar la contraseña de PostgreSQL'
        if !defined $password || $password eq '';

    my $dsn = 'dbi:Pg:dbname=inscripciones;host=127.0.0.1;port=5432';

    my $dbh = DBI->connect(
        $dsn,
        'postgres',
        $password,
        {
            RaiseError     => 1,
            PrintError     => 0,
            AutoCommit     => 1,
            pg_enable_utf8 => 1
        }
    );

    return $dbh;
}

1;