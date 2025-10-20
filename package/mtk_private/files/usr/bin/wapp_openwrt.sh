#!/bin/sh

########################################
# define parameters
########################################

wifi_2g=`uci -q get wireless.radio0.wirelessmode`
wifi_5g=`uci -q get wireless.radio1.wirelessmode`
guest_on=`uci -q get wireless.guest.enable`
guest_2g_on=`uci -q get wireless.guest.enable2g`
guest_5g_on=`uci -q get wireless.guest.enable5g`
card1_main="ra0"
card1_ext="ra"
card2_main="rax0"
card2_ext="rax"

card1_nvram="dev1"
card2_nvram="dev2"

card1_dat=/etc/wireless/mediatek/mt7915.dbdc.b0.dat
card2_dat=/etc/wireless/mediatek/mt7915.dbdc.b1.dat

card1_exist=`ifconfig -a | grep ${card1_main}`
card2_exist=`ifconfig -a | grep ${card2_main}`

CONFDIR=/etc

########################################
# sanity check
########################################

#$1: 2860/rtdev , $2: ra0/rai0 $3: card_exist

killall wapp

### for certification use
if [ ! -f $CONFDIR/wapp_ap_ra0.conf ]; then
	cp $CONFDIR/wapp_ap_ra0_default.conf $CONFDIR/wapp_ap_ra0.conf
fi
if [ ! -f $CONFDIR/wapp_ap_rai0.conf ]; then
	cp $CONFDIR/wapp_ap_rai0_default.conf $CONFDIR/wapp_ap_rai0.conf
fi
if [ ! -f $CONFDIR/wapp_ap_wlan0.conf ]; then
	cp $CONFDIR/wapp_ap_wlan0_default.conf $CONFDIR/wapp_ap_wlan0.conf
fi
if [ ! -f $CONFDIR/wapp_ap_rax0.conf ]; then
	cp $CONFDIR/wapp_ap_rax0_default.conf $CONFDIR/wapp_ap_rax0.conf
fi

rm -rf /tmp/wapp*

wapp_intf_name=
########################################
# gen card1 config
########################################
all_inf_list="all_main_inf="
all_conf_list="conf_list="
if [ "$card1_exist" != "" -a "$wifi_2g" != "99" ]; then
	Bss_Num=`sed -n -e '/BssidNum/ s/.*\= *//p' $card1_dat`
	echo "$Bss_Num"
	all_inf_list="${all_inf_list}${card1_main};"    #add to all main inf list
	all_conf_list="${all_conf_list}$CONFDIR/wapp_ap_$card1_main.conf;"
	count=0
	while [ $count -lt $Bss_Num ]
	do
		if [ $count -eq 1 ] && [ "$guest_on" = "off" -o "$guest_2g_on" = "off" ];then 
		    break
		fi
		wapp_intf_name="${wapp_intf_name} -c${card1_ext}${count}"
		count=$( expr $count + 1 )
	done
	echo "card 1 $wapp_intf_name"
fi

########################################
# gen card2 config
########################################

if [ "$card2_exist" != "" -a "$wifi_5g" != "99" ]; then
	Bss_Num=`sed -n -e '/BssidNum/ s/.*\= *//p' $card2_dat`
	echo "$Bss_Num"
	all_inf_list="${all_inf_list}${card2_main};"    #append to all main inf list
	all_conf_list="${all_conf_list}$CONFDIR/wapp_ap_$card2_main.conf;"
	count=0
	while [ $count -lt $Bss_Num ]
	do
		if [ $count -eq 1 ] && [ "$guest_on" = "off" -o "$guest_5g_on" = "off" ];then 
		    break
		fi
		wapp_intf_name="${wapp_intf_name} -c${card2_ext}${count}"
		count=$( expr $count + 1 )
	done
	echo "card 2 $wapp_intf_name"
fi


########################################
# write conf_list, inf_list & start wapp daemon
########################################
if [ "$all_conf_list" != "" ]; then
	echo "${all_conf_list}" > $CONFDIR/wapp_ap.conf
fi
if [ "$all_inf_list" != "" ]; then
	echo "${all_inf_list}" > $CONFDIR/wapp_main_inf.conf
	#wapp -d1 -v2
	#Fix 11R Roaming Fail Issue.
	wapp -d1 -v2 $wapp_intf_name
fi

