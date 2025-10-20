#!/bin/sh -e

tp=`uci get wireless.transmit_power.level`

if [ "$tp" = 0 ] ; then   
	/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set SkuTableIdx 0
else
	/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set SkuTableIdx $(($tp - 1))
fi