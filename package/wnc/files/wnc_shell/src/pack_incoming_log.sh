#!/bin/sh


FULL_LOG_PATH=$1
FINAL_LOG=$2

dmesg | grep LOG_IN | cut -d ] -f 2| grep -v lo| cut -d " " -f 5,15 | tail -n 50 > $FULL_LOG_PATH

sed -i 's/=/ /g' $FULL_LOG_PATH

cat $FULL_LOG_PATH | cut -d " " -f 2,4 > $FINAL_LOG

