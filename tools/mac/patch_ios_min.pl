#!/usr/bin/perl
# extgen's iOS packaging sets no minimum version, so the library gets the one of the installed SDK ("built for newer iOS version" when a
# game links it). This puts 15.0, GameMaker's own, on both configure lines. Runs after extgen; running it twice does no harm.
use strict; use warnings;
my $f = shift or die "usage: patch_ios_min.pl <extgen_xcframework_package.cmake>";
open(my $i, '<:raw', $f) or die "$f: $!"; local $/; my $t = <$i>; close $i;
$t =~ s/^([ \t]*)(-DCMAKE_OSX_SYSROOT=\$\{SDK_(?:DEVICE|SIM)\}(\r?\n))(?![ \t]*-DCMAKE_OSX_DEPLOYMENT_TARGET)/$1$2$1-DCMAKE_OSX_DEPLOYMENT_TARGET=15.0$3/mg;
my $n = () = $t =~ /-DCMAKE_OSX_DEPLOYMENT_TARGET=15\.0/g;
die "patch_ios_min: $n configure lines instead of 2, extgen has changed\n" if $n != 2;
open(my $o, '>:raw', $f) or die "$f: $!"; print $o $t; close $o;
print "iOS minimum 15.0 set\n";
