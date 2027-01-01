use strict;      # satisfy linter
use warnings;    # satisfy linter

=pod

=head1 requires_by_perl

Semantic helper to simplify management of modules which have changed
their required Perl version (directly or via dependencies)

    requires_by_perl 'Module',
        prior     5.010 => 'use version X',
        prior     5.012 => 'use version Y',
        otherwise skip
        ;

=head1 prior

    prior VERSION => VERSION_SPEC, ...

    requires_by_perl 'Module',
        prior 5.010 => skip,
        ;

Semantic helper function to give data meaning,
which version of a module should be installed for a Perl version
prior to specified version.

=head1 otherwise

    otherwise VERSION_SPEC

    requires_by_perl 'Module',
        prior 5.010 => skip,
        otherwise '5.0',
        ;

Semantic sugar function to give data meaning,
which version of a module to install when none of the previous
L</prior> expressions match.

=head1 skip

    prior 5.010 => skip,
    otherwise skip,

Semantic helper function representing L<VERSION_SPEC> with the meaning:
do not install explicitly.

=cut

sub requires_by_perl {
	my @requires = (shift);

	while (@_) {
		shift, next
			unless @_ == 1 || $] < shift
			;

		my $version = shift;
		return unless defined $version;

		push @requires, $version;
		last;
	}

	requires @requires;
}

sub prior { @_ }
sub otherwise { @_ }
sub skip { undef }

requires_by_perl 'App::cpanoutdated',
	;

requires_by_perl 'App::Prove',          # Upgrade to newest version
	;

requires_by_perl 'Carp::Assert::More',
	prior 5.010001 => skip,
	;

requires_by_perl 'CGI',
	;

requires_by_perl 'Code::TidyAll::Plugin::SortLines::Naturally',
	prior 5.012 => skip
	;

requires_by_perl 'Code::TidyAll::Plugin::Test::Vars',
	prior 5.012 => skip,
	;

requires_by_perl 'Code::TidyAll::Plugin::UniqueLines',
	prior 5.014 => skip,
	;

requires_by_perl 'Data::Compare',
	;

requires_by_perl 'Data::OptList',
	prior 5.012 => '==0.113',
	otherwise skip
	;

requires_by_perl 'Data::Section',
	prior 5.012 => '==0.200007',
	otherwise skip,
	;

requires_by_perl 'DateTime::Format::Duration',
	;

requires_by_perl 'DateTime::Format::ISO8601',
	;

requires_by_perl 'DBI',
	prior 5.012 => '==1.651',
	;

requires_by_perl 'Devel::CheckOS',
	;

requires_by_perl 'Devel::Cover',
	prior 5.010 => skip,
	prior 5.012 => '==1.42',
	prior 5.020 => '==1.51',
	;

requires_by_perl 'Devel::Cover::Report::Codecov',
	prior 5.010 => skip,
	;

requires_by_perl 'Devel::Cover::Report::Coveralls',
	prior 5.010 => skip,
	prior 5.020 => '<1.0',
	;

requires_by_perl 'Dist::Zilla::Plugin::AssertOS',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Bugtracker',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::CheckChangeLog',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Clean',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::CopyFilesFromBuild::Filtered',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::CopyFilesFromRelease',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::CopyrightYearFromGit',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Deprecated',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::DOAP',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Git::Contributors',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::GitHubREADME::Badge',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::InlineFilesMARCEL',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::InsertCopyright',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::InstallRelease',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::MakeMaker::Highlander',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::NextVersion::Semantic',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::OnlyCorePrereqs',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::OurPkgVersion',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Regenerate::AfterReleasers',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::ReportVersions::Tiny',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::SchwartzRatio',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::StaticInstall',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Test::PAUSE::Permissions',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Test::Perl::Critic',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Test::DistManifest',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Test::ReportPrereqs',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Test::UnusedVars',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::VerifyPhases',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::PluginBundle::Author::DOMM',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::PluginBundle::Author::ETHER',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::ContributorsFile',
	prior 5.022 => skip,
	prior 5.036 => '==0.3.0',
	;

requires_by_perl 'Dist::Zilla::PluginBundle::Author::OALDERS',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::PluginBundle::DROLSKY',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::PluginBundle::Milla',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::PluginBundle::RJBS',
	prior 5.022 => skip,
	prior 5.026 => '==5.023',
	prior 5.034 => '==5.025',
	otherwise	   '>5.028' # 5.028 requires v5.36 whereas following versions only v5.34, so omit it
	;

requires_by_perl 'Dist::Zilla::PluginBundle::Starter::Git',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::CopyReadmeFromBuild',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::HasVersionTests',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Homepage',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::KwaliteeTests',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::ReportVersions',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Signature',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::SourceHutMeta',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Plugin::Test::CheckChanges',
	prior 5.022 => skip,
	;

requires_by_perl 'Dist::Zilla::Role::BundleDeps',
	prior 5.022 => skip,
	;

requires_by_perl 'ExtUtils::MakeMaker',
	;

requires_by_perl 'File::Temp',
	;

requires_by_perl 'Furl',                # Transitive dependency of Devel::Cover::Report::Codecov
	prior 5.010 => skip,
	prior 5.024 => '==3.16',
	otherwise skip
	;

requires_by_perl 'HTML::Form',
	;

requires_by_perl 'HTML::Tagset',        # Transitive dependency of Plack
	prior 5.010 => '==3.20',
	otherwise skip
	;

requires_by_perl 'HTML::TreeBuilder',
	;

requires_by_perl 'HTTP::Daemon',
	;

requires_by_perl 'HTTP::Server::Simple',
	;

requires_by_perl 'IO::Socket::IP',
	prior 5.014 => '==0.41',
	;

requires_by_perl 'JSON::PP',            # bin/versions.pl; core only from 5.14
	;

requires_by_perl 'List::MoreUtils',
	;

requires_by_perl 'Minilla',
	prior 5.010 => skip,
	;

requires_by_perl 'Module::Build',
	;

requires_by_perl 'Module::Build::Version',
	prior 5.020 => skip,
	;

requires_by_perl 'Perl::Critic',
	prior 5.010 => '==1.140',           # v.142 - failing test t/20_policies.t
	otherwise      '>= 1.144',
	;

requires_by_perl 'Perl::Critic::Bangs',
	prior 5.010001 => skip,
	;

requires_by_perl 'Perl::Tidy', '>= 20220217',
	;

requires_by_perl 'Plack',
	prior 5.010 => undef,               # requires Pod::Usage >= 1.36 (podlators)
	prior 5.012 => '==1.0050',
	otherwise skip
	;

requires_by_perl 'Plack::Test',
	prior 5.012 => skip
	;

requires_by_perl 'Pod::Coverage::TrustPod',
	prior 5.014 => skip,
	;

requires_by_perl 'Pod::Man',
	prior 5.010 => '==4.14',
	prior 5.012 => '==5.01',
	;

requires_by_perl 'Pod::Readme',
	prior 5.012 => skip,
	;

requires_by_perl 'Pod::Usage',          # Dependency of Plack
	prior 5.010 => skip,    # Plack already skipped for < 5.010; v1.70 no longer installs on 5.8
	otherwise  skip
	;

requires_by_perl 'Pod::Spell', '>= 1.25',
	;

requires_by_perl 'RDF::DOAP::Lite',
	;

requires_by_perl 'Software::License::Perl_5',
	prior 5.012 => '==0.104004',
	;

requires_by_perl 'Sub::Exporter',
	prior 5.012 => '==0.990',
	otherwise skip
	;

requires_by_perl 'Sub::Retry',          # Transitive dependency of Devel::Cover::Report::Codecov
	prior 5.010 => skip,
	prior 5.024 => '==0.06',
	otherwise skip
	;

requires_by_perl 'Test2::Bundle::Extended',
	;

requires_by_perl 'Test2::Harness',
	prior 5.010 => skip,
	prior 5.026 => '==1.000156',    # 1.000170+ requires List::Util >= 1.44; Perl 5.24 ships 1.4202
	prior 5.030 => '==1.000170',    # 1.000171+ added App::Yath::Script dep which breaks Perl 5.026-5.029
	;

requires_by_perl 'Test2::Harness::Renderer::JUnit',
	prior 5.010001 => skip,
	prior 5.030    => skip,    # 1.000005 (only release) requires Test2::Harness >= 1.000172
	;

requires_by_perl 'Test2::Plugin::NoWarnings',
	;

requires_by_perl 'Test2::Suite',
	;

requires_by_perl 'Test2::Tools::Explain',
	;

requires_by_perl 'Test::Builder',
	;

requires_by_perl 'Test::Class',
	;

requires_by_perl 'Test::Compile',
	prior 5.010 => skip,
	;

requires_by_perl 'Test::CPAN::Meta',
	;

requires_by_perl 'Test::Deep',
	prior 5.012 => '==1.130',
	otherwise skip
	;

requires_by_perl 'Test::DatabaseRow',
	;

requires_by_perl 'Test::Differences',
	;

requires_by_perl 'Test::Distribution',
	;

requires_by_perl 'Test::EOL',
	;

requires_by_perl 'Test::Exception',
	;

requires_by_perl 'Test::FailWarnings',
	;

requires_by_perl 'Test::Fatal',
	prior 5.012 => '==0.017',
	;

requires_by_perl 'Test::File',
	;

requires_by_perl 'Test::HTML::Lint',
	;

requires_by_perl 'Test::LongString',
	;

requires_by_perl 'Test::MinimumVersion',
	;

requires_by_perl 'Test::Memory::Cycle',
	;

requires_by_perl 'Test::MockModule',
	prior 5.010 => '==0.175',            # since 0.176 t/mock_strict.t is failing
	prior 5.012 => '==0.178',
	;

requires_by_perl 'Test::MockObject',
	;

requires_by_perl 'Test::MockTime',
	;

requires_by_perl 'Test::Mock::Simple',
	;

requires_by_perl 'Test::Mojibake',
	;

requires_by_perl 'Test::More',
	;

requires_by_perl 'Test::Most',
	;

requires_by_perl 'Test::Needs',
	;

requires_by_perl 'Test::NoTabs',
	;

requires_by_perl 'Test::NoWarnings',
	;

requires_by_perl 'Test::Output',
	;

# The dependency Getopt::Long::Descriptive requires 5.012
requires_by_perl 'Test::PAUSE::Permissions',
	prior 5.012 => skip,
	;

requires_by_perl 'Test::Perl::Critic',
	;

requires_by_perl 'Test::Pod',
	;

requires_by_perl 'Test::Pod::Coverage',
	;

requires_by_perl 'Test::Portability::Files',
	;

requires_by_perl 'Test::RequiresInternet',
	;

requires_by_perl 'Test::Requires',
	;

requires_by_perl 'Test::Requires::Git',
	;

requires_by_perl 'Test::Script',
	;

requires_by_perl 'Test::Simple',
	;

requires_by_perl 'Test::Spelling',
	;

requires_by_perl 'Test::Strict',
	;

requires_by_perl 'Test::Synopsis',
	;

requires_by_perl 'Test::Taint',
	;

requires_by_perl 'Test::TCP',           # Transitive dependency of Plack and Furl
	prior 5.010 => skip,
	prior 5.024 => '==2.22',
	otherwise skip
	;

requires_by_perl 'Test::Trap',
	;

requires_by_perl 'Test::UseAllModules',
	;

requires_by_perl 'Test::Vars',
	prior 5.010 => skip,
	;

requires_by_perl 'Test::Version',
	;

requires_by_perl 'Test::Warn',
	;

requires_by_perl 'Test::Warnings',
	;

requires_by_perl 'Test::WWW::Mechanize',
	prior 5.010 => skip,
	;

requires_by_perl 'WWW::Mechanize',
	;

requires_by_perl 'YAML::XS',
	;

