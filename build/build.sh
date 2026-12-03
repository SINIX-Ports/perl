#!/bin/sh
# build.sh - build one Perl 5.10.1 variant from the saved config.sh
#   usage: sh build.sh gcc|cds-o32|cds-n32
#   TOP    work directory   (default: ./work)   -> $TOP/<v>/perl-5.10.1
#   STAGE  install staging  (default: $TOP/stage)
# The CDS++ variants need a valid compiler licence in the environment.
v=$1
case "$v" in
gcc|cds-o32|cds-n32) ;;
*) echo "usage: $0 gcc|cds-o32|cds-n32" >&2; exit 2 ;;
esac
HERE=`dirname $0`; REPO=`cd $HERE/.. && pwd`
TOP=${TOP:-`pwd`/work}; STAGE=${STAGE:-$TOP/stage}
[ -d $TOP/$v ] || mkdir -p $TOP/$v || exit 1
[ -d $STAGE/$v ] || mkdir -p $STAGE/$v || exit 1
cd $TOP/$v || exit 1
if [ ! -d perl-5.10.1 ]; then
	gzip -dc $REPO/src/perl-5.10.1.tar.gz | ${TAR:-gtar} xf - || exit 1
fi
cd perl-5.10.1 || exit 1
if [ $v = cds-n32 ]; then
	cp $REPO/config/cds-n32/svr4.sh hints/svr4.sh.new &&
	    mv -f hints/svr4.sh.new hints/svr4.sh || exit 1
fi
cp $REPO/config/$v/config.sh config.sh || exit 1
chmod u+w config.sh
sh Configure -S < /dev/null || exit 1
${GMAKE:-gmake} || exit 1
# Manual pages come from the gcc build only (package SNIpl-MAN); installman
# takes well over an hour on an R4000.
t=install.perl; [ $v = gcc ] && t=install
${GMAKE:-gmake} $t DESTDIR=$STAGE/$v
