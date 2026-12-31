use strict;
use warnings;
use File::Temp qw(tempfile);
use Test::More;

local $ENV{BPHOME} = 'lib';
my ($fh, $file) = tempfile(SUFFIX => '.bib', UNLINK => 1);
print $fh <<'BIB';
@article{one, title={A}}
@STRING{x="y"}
@preamble{"z"}
@Comment{Ignore this}
@book{two, title={B}}

BIB
close $fh or die $!;

for my $mode ([], ['-nospec']) {
    open my $out, '-|', $^X, 'bin/count.pl', @$mode, $file or die $!;
    my @lines = <$out>;
    ok close($out), 'count.pl exited successfully';
    is $lines[-1], "$file has 2 records.\n", 'count only bibliography entries';
    is_deeply \@lines, ["    1 article\n", "    1 book\n", "$file has 2 records.\n"],
        'list only real entry types' unless @$mode;
}
done_testing;
