: ${CDS_DEMO_KEY:?CDS++ licence key not set}; export CDS_DEMO_KEY
PATH=/home/claude/bin:/home/tools/bin:/opt/CDS++/bin:/usr/bin:/usr/sbin:/usr/ccs/bin:/usr/ucb; export PATH
cd /home/claude/relperl/cds-n32/perl-5.10.1
OPTS="-des -Dcc=/opt/CDS++/bin/cc -Dld=/opt/CDS++/bin/cc"
OPTS="$OPTS -Dmake=gmake -Duserelocatableinc -Dusemymalloc=n -Doptimize=-O2"
OPTS="$OPTS -Di_fp=undef -Dman1dir=none -Dman3dir=none"
OPTS="$OPTS -Dprefix=/opt/perl-5.10.1-cds-n32"
sh Configure $OPTS > /home/claude/relperl/cds-n32/conf.log 2>&1
echo CONF_RC=$? >> /home/claude/relperl/cds-n32/conf.log
touch /home/claude/relperl/cds-n32/CONF_DONE
