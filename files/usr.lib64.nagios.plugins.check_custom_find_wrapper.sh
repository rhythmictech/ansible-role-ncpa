#!/bin/bash

FINDARGS=$1
WARN=$2
CRIT=$3

find_bin=$(which find)
if [ $? -ne 0 ] ; then
       echo "UNKNOWN - No find in PATH"
       exit 3
fi
# use find...
rc=$($find_bin $FINDARGS |wc -l)
if [ $rc -lt $CRIT ] ; then
        echo "CRIT - less than $CRIT files match"
        exit 2
elif [ $rc -lt $WARN ] ; then
	    echo "WARN - less than $WARN files match"
	    exit 1
fi

echo "OK - $rc files match"
