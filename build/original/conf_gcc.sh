PATH=/home/claude/bin:/home/tools/bin:/opt/MAXedXM/bin:/usr/bin:/usr/sbin:/opt/bin:/usr/ccs/bin:/usr/ucb
export PATH
cd /home/claude/relperl/gcc/perl-5.10.1
rm -f /home/claude/relperl/gcc/CONF_DONE
sh Configure -des -Dcc=gcc -Dmake=gmake -Duserelocatableinc -Dprefix=/opt/perl-5.10.1-gcc -Di_fp=undef > /home/claude/relperl/gcc/conf.log 2>&1
echo CONF_RC=$? >> /home/claude/relperl/gcc/conf.log
touch /home/claude/relperl/gcc/CONF_DONE
