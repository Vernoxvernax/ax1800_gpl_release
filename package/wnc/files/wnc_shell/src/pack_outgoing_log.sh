#!/bin/sh


FULL_LOG_PATH=$1
FINAL_LOG=$2

dmesg | grep LOG_OUT | cut -d ] -f 2| grep -v lo| cut -d " " -f 4,5,13 | tail -n 50 > $FULL_LOG_PATH

sed -i 's/=/ /g' $FULL_LOG_PATH

cat $FULL_LOG_PATH | cut -d " " -f 2,4,6 > $FINAL_LOG

