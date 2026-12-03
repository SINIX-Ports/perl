#!/bin/sh
# mkpkg.sh - SVR4 packages from the staged installs
#   usage: STAGE=<dir> OUT=<dir> sh mkpkg.sh gcc|cds-o32|cds-n32|man ...
# Start it detached (echo "sh ..." | at now): pkgtrans dies with the login
# session and leaves a truncated datastream behind.
PATH=/usr/bin:/usr/sbin:/usr/ccs/bin; export PATH
HERE=`dirname $0`; HERE=`cd $HERE && pwd`
: ${STAGE:?} ${OUT:?}
SPOOL=$OUT/spool; W=$OUT/work; rc=0
for d in $SPOOL $W; do [ -d $d ] || mkdir -p $d || exit 1; done
own() { awk 'NF==6 { $5="root"; $6="other" } { print }'; }
for t in "$@"; do
	S=$STAGE/$t/opt/perl-5.10.1-$t
	case $t in
	gcc)     p=SNIpl-gcc a=R3000 n="Perl 5.10.1 relocatable (gcc 3.0.2, O32)" ;;
	cds-o32) p=SNIpl-o32 a=R3000 n="Perl 5.10.1 relocatable (CDS++ cc, O32)" ;;
	cds-n32) p=SNIpl-n32 a=R4000 n="Perl 5.10.1 relocatable (CDS++ cc, N32/64 Bit)" ;;
	man)     p=SNIpl-MAN a=all   n="Perl 5.10.1 manual pages (man1, man3)"
	         S=$STAGE/gcc/opt/perl-5.10.1-gcc ;;
	*)       echo "unknown variant $t" >&2; exit 2 ;;
	esac
	rm -rf $W/$p $SPOOL/$p; mkdir $W/$p; cd $W/$p || exit 1
	{
		echo "PKG=$p"; echo "NAME=$n"; echo "ARCH=$a"; echo "VERSION=5.10.1"
		echo "CATEGORY=application"; echo "BASEDIR=/opt"; echo "VENDOR=SINIX-Ports"
	} > pkginfo
	{
		echo "i pkginfo"
		if [ $t = man ]; then
			cp $HERE/man/postinstall $HERE/man/preremove .
			echo "i postinstall"; echo "i preremove"
		fi
		echo "d none perl-5.10.1-$t 0755 root other"
		if [ $t = man ]; then
			pkgproto $S/man=perl-5.10.1-man/man
		else
			pkgproto $S/bin=perl-5.10.1-$t/bin $S/lib=perl-5.10.1-$t/lib
		fi | own
	} > proto
	f=$OUT/perl-5.10.1-$t.pkg; rm -f $f
	pkgmk -o -d $SPOOL -f proto > mk.log 2>&1 &&
	    pkgtrans -s $SPOOL $f $p > trans.log 2>&1 &&
	    pkgchk -d $f $p > chk.log 2>&1
	r=$?; echo "$p RC=$r"; [ $r = 0 ] || rc=1
done
exit $rc
