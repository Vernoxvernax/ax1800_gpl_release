#!/bin/sh

[ -f "$USER_DHCPSCRIPT" ] && . "$USER_DHCPSCRIPT" "$@"

. /usr/share/libubox/jshn.sh

json_init
json_add_array env
hotplugobj=""

hotplugenv=""
hostname=""
avahi_host=""

case "$1" in
	add | del | old | arp-add | arp-del)
		json_add_string "" "MACADDR=$2"
		json_add_string "" "IPADDR=$3"
		hotplugenv="$hotplugenv MACADDR=$2 IPADDR=$3"
	;;
esac

case "$1" in
	add | del | old)
		if [ "$4" = "" -a $3 != "" -a -f /usr/bin/avahi-resolve ]; then
			avahi_host=`/usr/bin/avahi-resolve -a $3 | cut -f 2`
		fi
		if [ "$4" != "" ]; then
			hostname=$4
		elif [ "$avahi_host" != "" ]; then
			hostname=$avahi_host
		fi
	;;
esac

case "$1" in
	add)
		json_add_string "" "ACTION=add"
		json_add_string "" "HOSTNAME=$hostname"
		hotplugenv="$hotplugenv ACTION=$1 HOSTNAME=$hostname"
		hotplugobj="dhcp"
	;;
	del)
		json_add_string "" "ACTION=remove"
		json_add_string "" "HOSTNAME=$hostname"
		hotplugenv="$hotplugenv ACTION=remove HOSTNAME=$hostname"
		hotplugobj="dhcp"
	;;
	old)
		json_add_string "" "ACTION=update"
		json_add_string "" "HOSTNAME=$hostname"
		hotplugenv="$hotplugenv ACTION=update HOSTNAME=$hostname"
		hotplugobj="dhcp"
	;;
	arp-add)
		json_add_string "" "ACTION=add"
		hotplugenv="$hotplugenv ACTION=add"
		hotplugobj="neigh"
	;;
	arp-del)
		json_add_string "" "ACTION=remove"
		hotplugenv="$hotplugenv ACTION=remove"
		hotplugobj="neigh"
	;;
	tftp)
		json_add_string "" "ACTION=add"
		json_add_string "" "TFTP_SIZE=$2"
		json_add_string "" "TFTP_ADDR=$3"
		json_add_string "" "TFTP_PATH=$4"
		hotplugenv="$hotplugenv ACTION=add TFTP_SIZE=$2 TFTP_ADDR=$3 TFTP_PATH=$4"
		hotplugobj="tftp"
	;;
esac

json_close_array env

hotplug_support=`ubus list 2> /dev/null | grep hotplug`
if [ "$hotplug_support" = "" ]; then
	[ -n "$hotplugobj" ] && env -i $hotplugenv /sbin/hotplug-call $hotplugobj;
else
[ -n "$hotplugobj" ] && ubus call hotplug.${hotplugobj} call "$(json_dump)"
fi
