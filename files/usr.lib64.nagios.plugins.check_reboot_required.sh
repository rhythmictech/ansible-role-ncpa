#!/bin/bash

# Simple check cribbed from
# http://serverfault.com/questions/122178/how-can-i-check-from-the-command-line-if-a-reboot-is-required-on-rhel-or-centos
# Modified so that Nagios can alert if a reboot is necessary for a kernel or library reload
# Checks for loaded libraries with no inodes as well as kernel packages.

PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin:/root/bin

NEW_KERN=0
DEAD_FILES=0

die () {
    printf "Error, exiting: "
    echo $@
    exit 1
}

for X in lsof wc column awk rpm sed head uname dd tr cut date logger shutdown; do
    which "${X}" >/dev/null 2>&1 || die "required application ${X} not found"
done

DATEY="$(date +%Y%m%d-%H%M%S)"
TMPFILE=/tmp/"$(dd if=/dev/urandom bs=1 count=256 2>/dev/null |tr -c -d '0-9a-f' |cut -c-7)"

[ $TMPFILE == "/tmp/" ] && die
echo "### Reboot automation notice: ${DATEY} ###" > "${TMPFILE}"

# this check is modified to exclude what seem to be normally orphanned files/sockets.
lsof +c0 -d DEL | grep -v '\s/SYSV' |awk 'NR==1 || !/dev\/zero/ {print $2,$1,$4,$NF}' | grep -v "\(passwd\|dbus-daemon\|sssd\|tuned\|ncpa_posix_list\|nginx\|initgroups\|\/tmp\/\|\/selinux\/targeted\|\/app\/atlassian\/application-data\/jira\/caches\)" | column -t >> "${TMPFILE}"


if [ $(cat ${TMPFILE} |wc -l) -gt 2 ]; then
    DEAD_FILES=1
else
    echo "### Reboot automation notice: ${DATEY} ###" > "${TMPFILE}"
fi

C_KERN="kernel-$(uname -r)"
A_KERN="$(rpm -q --last kernel |head -1 |sed 's|\s\+.*$||')"

[ $A_KERN != $C_KERN ] && NEW_KERN=1 && printf "Running $C_KERN, but $A_KERN available\n" >> "${TMPFILE}"

[ -f "${TMPFILE}" ] && rm -f "${TMPFILE}"

if [[ $DEAD_FILES -eq 0 && $NEW_KERN -eq 0 ]]; then
    echo reboot not required
    exit 0
else
    [ $DEAD_FILES -ne 0 ] && echo -n "Processes running with broken links to executables, "
    [ $NEW_KERN -ne 0 ] && echo -n "New kernel available, "
    echo REBOOT REQUIRED
    exit 2
fi
