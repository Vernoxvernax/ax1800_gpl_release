#!/bin/sh 

save_file=$1
tmp_new_sta=/tmp/tmp_new_sta
tmp_del_sta=/tmp/tmp_del_sta
tmp_wireless_sta=/tmp/tmp_wireless_sta
rm -f $tmp_new_sta
rm -f $tmp_del_sta
rm -f $tmp_wireless_sta

current_time=$(date +%s)
elapsed_time=$(cat /proc/uptime | awk '{print int($1)}')
boot_timestamp=`expr $current_time - $elapsed_time`
boot_time_date=$(date --date=@$boot_timestamp +%Y-%m-%d\ %X)


if [ -f $save_file ]; then
	rm -f $save_file
fi

echo "==========[Login]==========" >> $save_file
cat /var/log/web_login.log | tail -n 20 >> $save_file

echo "" >> $save_file
echo "=========[Wireless]=========" >> $save_file
dmesg | grep -E '] New Sta:' -A7 | grep -E '] New Sta:|wdev'  >> $tmp_new_sta
dmesg | grep -E '] Del Sta:' -B1 | grep -E '] Del Sta:|wdev'  >> $tmp_del_sta
dmesg | grep -E '] New Sta:|] Del Sta:' | tail -n 160 >> $tmp_wireless_sta

while read line; do
    line_temp_timestamp=$(echo "$line" | awk '{print int($2)}')
	line_real_timestamp=`expr $boot_timestamp + $line_temp_timestamp`
	line_time_date=$(date --date=@$line_real_timestamp +%Y-%m-%d\ %X)
	line_type=$(echo "$line" | awk '{print $3}')
	line_mac=$(echo "$line" | awk '{print $4}')
	
	#2.4G: wdev_idx=0; 5G: wdev_idx=2;
	line_without_left_bracket=$(echo "$line" | cut -c2-)
	if [ "$line_type" = "New" ]; then
		line_band=$(cat $tmp_new_sta | grep "$line_without_left_bracket" -A1 | grep wdev_idx | awk '{print $4}' | cut -d '=' -f2)
	else # Del
		line_band=$(cat $tmp_del_sta | grep "$line_without_left_bracket" -B1 | grep wdev_idx | awk '{print $4}' | cut -d '=' -f2)
	fi
	
	# transfer band
	if [ "$line_band" = "0" ]; then
		line_band="2.4G"
	else # 2
		line_band="5G"
	fi
	 
	echo "$line_time_date $line_type $line_mac [$line_band]" >> $save_file
done < $tmp_wireless_sta

echo "" >> $save_file
echo "==========[CSRF]==========" >> $save_file
cat /tmp/csrf_time | tail -n 20 >> $save_file

#echo "" >> $save_file
#echo "==========[Time]==========" >> $save_file
#echo "current_time=[$current_time]" >> $save_file
#echo "elapsed_time=[$elapsed_time]" >> $save_file
#echo "boot_timestamp=[$boot_timestamp]" >> $save_file
#echo "boot_time_date=[$boot_time_date]" >> $save_file




