#!/bin/sh -e
#
#
# WNC_Gary: update WiFi dat from luci configure
#

qos_on=`uci get qos_database.summary.wifi_wmm`
ack_on=`uci get qos_database.summary.wifi_ack`

if [ "$qos_on" = "on" ] || [ "$qos_on" = "" ]; then   
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WmmCapable 1
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WmmCapable 1
else
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WmmCapable 0
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WmmCapable 0
fi
if [ "$ack_on" = "on" ] || [ "$ack_on" = "" ]; then
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AckPolicy 0
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AckPolicy 0
else
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AckPolicy 1
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AckPolicy 1
fi
