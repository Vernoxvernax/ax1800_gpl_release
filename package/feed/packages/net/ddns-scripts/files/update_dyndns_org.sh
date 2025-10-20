#.Distributed under the terms of the GNU General Public License (GPL) version 2.0
#.2014-2015 Christian Schoenebeck <christian dot schoenebeck at gmail dot com>

echo "################ dyddns.org script" >> /dev/console
write_log 7 "################ dyddns.org script"


local __UPDURL="http://[USERNAME]:[PASSWORD]@members.dyndns.org/nic/update?system=[SYSTEM]&hostname=[DOMAIN]&myip=[IP]&wildcard=[WILDCARD]&mx=[MAILSERVER]&backmx=[BACKMX]"
[ -z "$username" ] && write_log 14 "Service section not configured correctly! Missing 'username'"
[ -z "$password" ] && write_log 14 "Service section not configured correctly! Missing 'password'"

system=`uci get ddns.myddns_ipv4.system`
wildcard=`uci get ddns.myddns_ipv4.wildcard`
backmx=`uci get ddns.myddns_ipv4.backupmx`
mx=`uci get ddns.myddns_ipv4.mailexchange`

echo "URL_USER=$URL_USER" >> /dev/console
echo "URL_PASS=$URL_PASS" >> /dev/console
echo "domain=$domain" >> /dev/console
echo "__IP=$__IP" >> /dev/console
echo "system=$system" >> /dev/console
echo "wildcard=$wildcard" >> /dev/console
echo "mx=$mx" >> /dev/console
echo "backmx=$backmx" >> /dev/console



write_log 7 "sending real IP to 'dyndns.org'"
__URL=$(echo $__UPDURL | sed -e "s#\[USERNAME\]#$URL_USER#g" -e "s#\[PASSWORD\]#$URL_PASS#g" \
-e "s#\[SYSTEM\]#$system#g" -e "s#\[DOMAIN\]#$domain#g" -e "s#\[IP\]#$__IP#g" \
-e "s#\[WILDCARD\]#$wildcard#g" -e "s#\[MAILSERVER\]#$mx#g" -e "s#\[BACKMX\]#$backmx#g")
[ $use_https -ne 0 ] && __URL=$(echo $__URL | sed -e 's#^http:#https:#')
write_log 7 "<========== URL =========> $__URL"
echo "<========== URL =========> $__URL" > /dev/console
do_transfer "$__URL" || return 1
write_log 7 "'dyndns.org' answered:\n$(cat $DATFILE)"
grep -E "good|nochg" $DATFILE >/dev/null 2>&1
return $?
