#!/bin/sh
#1. Get remote PC's IP from remote_ip file
#2. According to remote_ip we can get remote MAC address
#3. Save remote PC's IP and MAC address.

remote_ip=`cat /etc/remote_ip`
uci set macaddr.@remote_device[0].IP=$remote_ip
macaddr=`cat /proc/net/arp | grep $remote_ip | awk '{print $4}'`
uci set macaddr.@remote_device[0].macaddr=$macaddr

