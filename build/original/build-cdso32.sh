: ${CDS_DEMO_KEY:?CDS++ licence key not set}; export CDS_DEMO_KEY
PATH=/home/claude/bin:/home/tools/bin:/opt/CDS++/bin:/usr/bin:/usr/sbin:/usr/ccs/bin:/usr/ucb; export PATH
cd /home/claude/relperl/cds-o32/perl-5.10.1
echo B_CONFIGS_START
sh Configure -S < /dev/null
echo B_MAKE_START
gmake
echo B_MAKE_RC=$?
touch /home/claude/relperl/cds-o32/BUILD_DONE
mkdir -p /home/claude/stage/cds-o32
echo B_INSTALL_START
gmake install DESTDIR=/home/claude/stage/cds-o32
echo B_INSTALL_RC=$?
touch /home/claude/relperl/cds-o32/INSTALL_DONE
