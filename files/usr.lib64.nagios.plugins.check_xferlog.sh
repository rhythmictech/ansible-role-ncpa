# ansible managed
#! /bin/bash

PROGNAME=`basename $0`
PROGPATH=`echo $0 | sed -e 's,[\\/][^\\/][^\\/]*$,,'`

. $PROGPATH/utils.sh


TIME=30

FILECT=$(find /var/log/xferlog -cmin -$TIME |wc -l)

if [ $FILECT -gt 0 ] ; then
  echo "OK - $FILECT files updated in last $TIME minutes"
  exit $STATE_OK
fi

echo "CRITICAL - 0 files updated in last $TIME minutes"
exit $STATE_CRITICAL
