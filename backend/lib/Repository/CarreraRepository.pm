package Repository::CarreraRepository;

use strict;
use warnings;

sub listar {
    my ($dbh) = @_;

    my $sql = q{
        SELECT id, nombre
        FROM carreras
        ORDER BY nombre
    };

    return $dbh->selectall_arrayref(
        $sql,
        { Slice => {} }
    );
}

sub buscar_por_id {
    my ($dbh, $id) = @_;

    return $dbh->selectrow_hashref(
        q{
            SELECT id, nombre
            FROM carreras
            WHERE id = ?
        },
        undef,
        $id
    );
}

1;