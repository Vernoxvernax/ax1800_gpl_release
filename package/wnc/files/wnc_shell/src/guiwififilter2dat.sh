#!/bin/sh -e
#
#
# WNC_Gary: update WiFi dat from luci configure
#

filter_status=`uci get wireless.macfilter.enable`
filter_mode=`uci get wireless.macfilter.mode`

echo $filter_status
echo $filter_mode

if [ "$filter_status" = "on" ]; then
     if [ "$filter_mode" = "deny" ]; then   
         /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AccessPolicy0 2
         /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AccessPolicy1 2
   	 /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AccessPolicy0 2
   	 /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AccessPolicy1 2
     else
         /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AccessPolicy0 1   
         /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AccessPolicy1 1   
         /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AccessPolicy0 1
         /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AccessPolicy1 1
     fi	
else   
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AccessPolicy0 0
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AccessPolicy1 0
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AccessPolicy0 0
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AccessPolicy1 0
fi

num=0
maclist=""
while [ "$num" -lt 32 ]
do
    temp=`uci get wireless.macfilter.mac$num`
    if [ "$temp" != "00:00:00:00:00:00" ]; then
        if [ "$maclist" = "" ]; then
            maclist=$temp
        else
            maclist="${maclist};$temp"
        fi
    fi 	
    num=`expr $num + 1`
done
echo $maclist 
#if [ "$maclist" != "" ]; then    
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AccessControlList0 "$maclist"     
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AccessControlList1 "$maclist"     
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AccessControlList0 "$maclist" 
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AccessControlList1 "$maclist" 
#fi

