PATH=/home/claude/bin:/home/tools/bin:/opt/MAXedXM/bin:/usr/bin:/usr/sbin:/opt/bin:/usr/ccs/bin:/usr/ucb
export PATH
cd /home/claude/relperl/gcc/perl-5.10.1
echo B_CONFIGS_START
sh Configure -S < /dev/null
echo B_MAKE_START
gmake
echo B_MAKE_RC=$?
touch /home/claude/relperl/gcc/BUILD_DONE
mkdir -p /home/claude/stage/gcc
echo B_INSTALL_START
gmake install DESTDIR=/home/claude/stage/gcc
echo B_INSTALL_RC=$?
touch /home/claude/relperl/gcc/INSTALL_DONE
