#!/bin/sh /etc/rc.common
# Copyright (C) 2006-2011 OpenWrt.org

FTP_USR_CONF_DIR="/etc/vsftpd/vsftpd_user_conf"
FTP_LOG_FIILE="/tmp/file_sharing"
FTP_WORKING_DIR="/tmp/ftp"

add_ftp_disk()
{
        ftp_disk_id=`uci get storage.ftp.disk_uuid`
        echo "storage_mount add_ftp_disk, ftp_disk_id=$ftp_disk_id" >> $FTP_LOG_FIILE

        for i in $(ls /dev/ | grep 'sd[a-z][1-9]')
        do
                current_id=`blkid -o value -s PARTUUID /dev/$i`
                if [ "$ftp_disk_id" ==  "$current_id" ]; then
                        echo "found ftp_disk_id $ftp_disk_id" >> $FTP_LOG_FIILE
                        if [ ! -d "$FTP_WORKING_DIR" ]; then
                            mkdir -p $FTP_WORKING_DIR
                            sync
                        fi
			mm=`mount | grep "$FTP_WORKING_DIR" | grep "/dev/$i"`
			if [ "" == "$mm" ]; then
                        mount /dev/$i $FTP_WORKING_DIR
			fi
                else
                        echo "ftp_disk_id: $ftp_disk_id, current_id: $current_id. ID MISMATCH!!!" >> $FTP_LOG_FIILE
                fi
        done
}

remove_ftp_disk()
{
        echo "vsftpd remove_ftp_disk folder $FTP_WORKING_DIR" >> $FTP_LOG_FIILE
        mounted=`mount | grep "$FTP_WORKING_DIR"`
        if [ "" != "$mounted" ]; then
            umount $FTP_WORKING_DIR
        fi
        
        if [ -d "$FTP_WORKING_DIR" ]; then
            rm -rf $FTP_WORKING_DIR
        fi
        sync
}

check_folder()
{
    if [ ! -d /var/run/vsftpd ]; then
        mkdir -m 0755 -p /var/run/vsftpd
    fi
    if [ ! -d "$FTP_USR_CONF_DIR" ]; then
        mkdir -m 0755 -p $FTP_USR_CONF_DIR
    fi
    add_ftp_disk
}

create_ftp_config() 
{
        echo "vsftpd - create_ftp_config" >>$FTP_LOG_FIILE

        ### clear the user from system, and add it back latter. ###
        ### It's because the access permission may changed ###
        total_user=`cat /etc/passwd | grep "/tmp/ftp" | awk 'BEGIN {FS=":"}; {print $1}'`
        for cur_user in $total_user
        do
                userdel $cur_user
                if [ -f "$FTP_USR_CONF_DIR/$cur_user" ]; then
                    rm -rf $FTP_USR_CONF_DIR/$cur_user
                fi
        done

        userCount=`uci get storage.summary.user_count`
        i=1
        while [ "$i" -le "$userCount" ]
        do
                userName=`uci get storage.user$i.name`
                ### add user to system ###
                if [ "1" == `uci get storage.user$i.permission` ]; then
                        useradd $userName -g "root" -s "/usr/sbin/nologin" -d "/tmp/ftp"
                        read_only="NO"
                        write_enable="YES"
                        upload_enable="YES"
                else
                        useradd $userName -s "/usr/sbin/nologin" -d "/tmp/ftp"
                        read_only="YES"
                        write_enable="NO"
                        upload_enable="NO"
                fi
                password=`uci get storage.user$i.password | base64 -d`
                echo -e "$password\n$password" | passwd $userName
                ### configure vsftp user ###
                echo "local_root=/tmp/ftp/" > $FTP_USR_CONF_DIR/$userName
                echo "anon_world_readable_only=$read_only" >> $FTP_USR_CONF_DIR/$userName
                echo "write_enable=$write_enable" >> $FTP_USR_CONF_DIR/$userName
                echo "anon_upload_enable=$upload_enable" >> $FTP_USR_CONF_DIR/$userName
                i=`expr $i + 1`
        done
        sync
}

start() {
        echo "vsftpd start" >>$FTP_LOG_FIILE
        stop
        enable=`uci get storage.ftp.enable`
        if [ "1" == "$enable" ]; then
            echo "vsftpd is enabled" >>$FTP_LOG_FIILE
            listen_port=`uci get storage.ftp.port`
            sed -i 's/listen_port=.*$/listen_port='"$listen_port"'/g' /etc/vsftpd.conf
            check_folder
            create_ftp_config
            service_start /usr/sbin/vsftpd
        else
            echo "vsftpd is sibabled" >>$FTP_LOG_FIILE
        fi
}

stop() {
        echo "vsftpd stop" >>$FTP_LOG_FIILE
        service_stop /usr/sbin/vsftpd
        remove_ftp_disk
	sh -c "sync; echo 3 > /proc/sys/vm/drop_caches"
}
restart(){
	start
}
