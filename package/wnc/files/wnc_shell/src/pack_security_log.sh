#!/bin/sh 

# Gen Security log from dmesg and Login
save_file=$1
filename5g=/var/log/5g_temp_protect.log
filename24g=/var/log/24g_temp_protect.log
filesize5g=$(ls -la "$filename5g" | awk '{ print $5}')
filesize24g=$(ls -la "$filename24g" | awk '{ print $5}')


if [ -f $save_file ]; then
	rm $save_file
fi

dmesg | grep -e "duty_percent" -e "Trigger Temp" | cut -d "]" -f 2 | tail -n 50 > /var/log/5g_temp_protect.log
dmesg | grep "EventThermalProtect" | cut -d "]" -f 2 | tail -n 50 > /var/log/24g_temp_protect.log

echo "[Login]" >> $save_file
cat /var/log/web_login.log | tail -n 20 >> $save_file



if [ $filesize5g -ne 0 ]; then	
	echo "[5G Thermal Protect log]" >> $save_file
	cat $filename5g | tail -n 15 >> $save_file
fi

if [ $filesize24g -ne 0 ]; then
echo "[2.4G Thermal Protect log]" >> $save_file
cat $filename24g |tail -n 15 >> $save_file
fi

