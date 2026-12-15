use strict;
use warnings;

use File::Temp qw( tempdir );
use FindBin    qw( $Bin );
use Test::More;

my $script = "$Bin/../bin/check-tags";

my %clean = (
    'latest-build-buster'          => 'buster',
    'latest-build-bookworm'        => 'bookworm',
    'latest-build-trixie'          => 'trixie,latest',
    'devel-build'                  => 'devel,devel-slim-bookworm',
    'build-buster-5.38'            => '5.38-buster,5.38',
    'build-buster-5.40'            => '5.40-buster',
    'build-bookworm-defaults-5.38' => '5.38-slim-bookworm',
    'build-trixie-defaults-5.40'   => '5.40-slim-trixie,5.40',
);

# BUSTER, BOOKWORM_EXTRA, BOOKWORM_DEFAULTS, TRIXIE_DEFAULTS, as in the workflow.
my @clean_lists = ( '["5.38","5.40"]', '[]', '["5.38"]', '["5.40"]' );

sub check_tags {
    my ( $files, @lists ) = @_;
    my $dir = tempdir( CLEANUP => 1 );
    for my $owner ( keys %$files ) {
        open my $fh, '>', "$dir/$owner" or die "$dir/$owner: $!";
        print {$fh} "$files->{$owner}\n";
        close $fh or die "$dir/$owner: $!";
    }
    my $output = qx{"$^X" "$script" "$dir" @{[ map { "'$_'" } @lists ]} 2>&1};
    return ( $? >> 8, $output );
}

subtest 'clean layout passes' => sub {
    my ( $exit, $output ) = check_tags( \%clean, @clean_lists );
    is $exit, 0, 'exit 0';
    like $output, qr/^Every tag has exactly one owner\.$/m, 'success line';
};

subtest 'tag owned by two jobs fails' => sub {
    my ( $exit, $output ) = check_tags(
        { %clean, 'build-buster-5.40' => '5.40-buster,5.40' },
        @clean_lists
    );
    is $exit, 1, 'exit 1';
    like $output,
        qr/^::error::Tag 5\.40 pushed by more than one job: build-buster-5\.40 build-trixie-defaults-5\.40$/m,
        'names the tag and both owners';
};

subtest 'expected version no job pushes fails' => sub {
    my ( $exit, $output ) = check_tags( \%clean, @clean_lists, '["5.42"]' );
    is $exit, 1, 'exit 1';
    like $output, qr/^::error::Tag 5\.42 pushed by no job$/m, 'names it';
};

subtest 'no job owns latest fails' => sub {
    my ( $exit, $output ) = check_tags(
        { %clean, 'latest-build-trixie' => 'trixie' },
        @clean_lists
    );
    is $exit, 1, 'exit 1';
    like $output, qr/^::error::Tag latest pushed by no job$/m, 'names it';
};

subtest 'malformed JSON fails' => sub {
    my ( $exit, $output ) = check_tags( \%clean, @clean_lists, '["5.42"' );
    isnt $exit, 0, 'non-zero exit';
    like $output, qr/, or \] expected while parsing array/,
        'reports the parse error';
    unlike $output, qr/Every tag has exactly one owner/, 'no success line';
};

subtest 'empty prepare output counts as []' => sub {
    my ($exit) = check_tags( \%clean, @clean_lists, q{} );
    is $exit, 0, 'exit 0';
};

done_testing;
