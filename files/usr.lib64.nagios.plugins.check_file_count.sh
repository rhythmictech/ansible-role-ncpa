#!/bin/sh

# Simple check to alert based on the number of files in a directory

PROGNAME=`basename $0`
PROGPATH=`echo $0 | sed -e 's,[\\/][^\\/][^\\/]*$,,'`

LIBEXEC="/usr/lib64/nagios/plugins"
. $LIBEXEC/utils.sh

if [ ! "$#" == 3 ] ; then
  echo "Usage: $PROGNAME <DIR> <WARN> <CRIT>"
  exit $STATE_CRITICAL
fi

DIR=$1
WARN=$2
CRIT=$3

if [ ! -d $DIR ] ; then
  echo "UNKNOWN - $DIR does not exist"
  exit $STATE_UNKNOWN
fi

CT=$(find $DIR -type f|wc -l)

if [ $CT -gt $CRIT ] ; then
  echo "CRIT - $DIR has more than $CRIT files ($CT)"
  exit $STATE_CRITICAL
fi

if [ $CT -gt $WARN ] ; then
  echo "WARN - $DIR has more than $WARN files ($CT)"
  exit $STATE_WARN
fi

echo "OK - $DIR has $CT files"
exit $STATE_OK
