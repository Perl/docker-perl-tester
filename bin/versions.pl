#!/usr/bin/perl
use strict;
use warnings;

use ExtUtils::Installed;
use JSON::PP ();

my $installed = ExtUtils::Installed->new();

my @module_names = sort $installed->modules();
my @modules = map {
    my $version = $installed->version($_);
    +{
        name    => $_,
        version => defined $version ? "$version" : undef,
    };
} @module_names;

my $data = {
    # $^V is a plain v-string (not a version object) before 5.10.
    perl_version => sprintf( 'v%vd', $^V ),
    modules      => \@modules,
};

print JSON::PP->new->canonical->pretty->encode($data);
