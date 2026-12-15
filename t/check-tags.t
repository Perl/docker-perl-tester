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
    'build-bookworm-extra-5.38'    => '5.38-slim-bookworm',
    'build-bookworm-defaults-5.42' => '5.42-slim-bookworm',
    'build-trixie-defaults-5.40'   => '5.40-slim-trixie,5.40',
    'build-trixie-defaults-5.42'   => '5.42-slim-trixie,5.42',
);

# BUSTER, BOOKWORM_EXTRA, BOOKWORM_DEFAULTS, TRIXIE_DEFAULTS, as in the workflow.
my @clean_lists
    = ( '["5.38","5.40"]', '["5.38"]', '["5.42"]', '["5.40","5.42"]' );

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
    my ( $exit, $output ) = check_tags( \%clean, @clean_lists, '["5.44"]' );
    is $exit, 1, 'exit 1';
    like $output, qr/^::error::Tag 5\.44 pushed by no job$/m, 'names it';
};

subtest 'no job owns a fixed tag fails' => sub {
    for (
        [ 'latest-build-trixie', 'trixie',              'latest' ],
        [ 'devel-build',         'devel-slim-bookworm', 'devel' ],
    ) {
        my ( $owner, $tags, $tag ) = @$_;
        my ( $exit, $output )
            = check_tags( { %clean, $owner => $tags }, @clean_lists );
        is $exit, 1, "$tag: exit 1";
        like $output, qr/^::error::Tag \Q$tag\E pushed by no job$/m,
            "$tag: names it";
    }
};

subtest 'malformed JSON or non-version items fail' => sub {
    for my $list (
        '["5.42"', 'null', '[[1]]', '["5.42",null]', '[""]',
        '["5.42\n::warning::injected"]', '["\n::warning::injected 5.42"]',
        '["5.42\n"]',                    '[5.40]', '[5.42]',
    ) {
        my ( $exit, $output ) = check_tags( \%clean, @clean_lists, $list );
        isnt $exit, 0, "$list: non-zero exit";
        like $output,
            qr/^::error::Version list 5 is not a JSON array of X\.Y versions$/m,
            "$list: names the argument";
        unlike $output, qr/injected|\[/, "$list: does not echo it";
        unlike $output, qr/Every tag has exactly one owner/,
            "$list: no success line";
    }
};

subtest 'list position counts skipped empty lists' => sub {
    my ( $exit, $output ) = check_tags( \%clean, q{}, '[[1]]', @clean_lists );
    isnt $exit, 0, 'non-zero exit';
    like $output,
        qr/^::error::Version list 2 is not a JSON array of X\.Y versions$/m,
        'list 2';
};

subtest 'empty prepare output counts as []' => sub {
    my ($exit) = check_tags( \%clean, @clean_lists, q{} );
    is $exit, 0, 'exit 0';
};

done_testing;
