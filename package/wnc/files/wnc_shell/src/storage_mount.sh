#!/bin/sh
TSMB_WORKING_DIR="/tmp/tsmb"
TSMB_CONF_FILE="/tmp/tsmb/tsmb.conf"
TSMB_LOG_FIILE="/tmp/file_sharing"
#TSMB_LOG_FIILE="/dev/console"
FTP_WORKING_DIR="/tmp/ftp"
ACTION=$1

add_storage_config()
{
    DEV=$1
    echo "storage_mount add_storage_config" >> $TSMB_LOG_FIILE
    totalDisk=`uci get storage.summary.disk_count`
    totalDisk=`expr $totalDisk + 1`
    uci set storage.summary.disk_count=$totalDisk
    uci set storage.disk$totalDisk='disk'
    uci set storage.disk$totalDisk.path=/mnt/$DEV
    usb_info=`blkid -o value -s PARTUUID /dev/$DEV`
    if [ "$usb_info" == "" ];then
      usb_info=`blkid -o value -s UUID /dev/$DEV`
    fi
    uci set storage.disk$totalDisk.uuid=$usb_info
    usb_info=`blkid -o value -s LABEL /dev/$DEV | grep '[^0-9a-zA-Z._ -]'`
    if [ "$usb_info" == "" ];then
      usb_info=`blkid -o value -s LABEL /dev/$DEV`
      if [ "$usb_info" == "" ];then
	echo "Label is empty"
        usb_info=`blkid -o value -s PARTUUID "/dev/$DEV"`
      else
        echo "Valid Label"
      fi
    else
      echo "Invalid Label"
      usb_info=`blkid -o value -s PARTUUID "/dev/$DEV"`
    fi
    if [ "$usb_info" == "" ];then
      usb_info=`blkid -o value -s UUID /dev/$DEV`
    fi
    uci set storage.disk$totalDisk.name="$usb_info"
    usb_info=`blkid -o value -s TYPE /dev/$DEV`
    uci set storage.disk$totalDisk.fstype=$usb_info
    usb_info=`df /mnt/$DEV | grep "$DEV" | awk '{ print $4}'`
    uci set storage.disk$totalDisk.capacity=$usb_info
    usb_info=`df /mnt/$DEV | grep "$DEV" | awk '{ print $3}'`
    uci set storage.disk$totalDisk.usage=$usb_info
    uci commit storage
}

clear_storage_config()
{
	totalDisk=`uci get storage.summary.disk_count`
	echo "storage_mount clear_storage_config, total $totalDisk" >> $TSMB_LOG_FIILE
	i=1
	while [ "$i" -le "$totalDisk" ]
	do
		uci delete storage.disk$i
		i=`expr $i + 1`
	done
	uci set storage.summary.disk_count=0
	uci commit storage
}
add_storage()
{
    echo "storage_mount add_storage"  >> $TSMB_LOG_FIILE
    for i in $(ls /dev/ | grep 'sd[a-z][1-9]')
    do
        storage_support=0
        echo "add_storage /dev/$i" >> $TSMB_LOG_FIILE
        if [ ! -d /mnt/$i ]; then
            mkdir -p /mnt/$i
        fi
        part_fs=`/usr/sbin/blkid -o value -s TYPE /dev/$i`
        echo "add_storage file system is $part_fs" >> $TSMB_LOG_FIILE
        case "$part_fs" in
            ntfs)
                mount -t ntfs /dev/$i /mnt/$i
                storage_support=1
             ;;
             vfat)
                mount -o iocharset=utf8,rw -o umask=002 /dev/$i /mnt/$i
                mount -o rw /dev/$i /mnt/$i
                #mount -t vfat /dev/$i /mnt/$i
                storage_support=1
            ;;
            ext | ext2 | ext3 | ext4)
                #mount -o iocharset=utf8,rw -o umask=002 /dev/$i /mnt/$i
                #mount -o rw /dev/$i /mnt/$i
                mount -v -t auto  -o rw /dev/$i /mnt/$i
                storage_support=1
            ;;
            exfat)
                mount -t exfat -o fmask=0000,dmask=0000 /dev/$i /mnt/$i
                storage_support=1
            ;;
            *)
                echo "add_storage not support file system: $part_fs" >> $TSMB_LOG_FIILE
                rm -rf /mnt/$i
            ;;
        esac
        if [ "$storage_support" = "1" ]; then
            add_storage_config $i
        fi
    done
}
remove_storage()
{
        for i in $(ls /mnt/ | grep 'sd')
        do
            echo "storage_mount: unmount /mnt/$i" >> $TSMB_LOG_FIILE
            umount /mnt/$i
            #if [ "$?" == "0" ]; then
            echo "storage_mount: remove directory /mnt/$i" >> $TSMB_LOG_FIILE
            rm -rf /mnt/$i
        done
        clear_storage_config
}
refresh()
{
    echo "storage_mount refresh" >> $TSMB_LOG_FIILE
    USB_DISK_COUNT=`uci get storage.summary.disk_count`
    for i in `seq 1 $USB_DISK_COUNT`; do   
        TNAMESPACE="storage.disk$i"
        TPATH=`uci get "$TNAMESPACE".path`
        DEVPATH=`mount | grep "$TPATH" | sed 's/ .*$//g'`
        usb_info=`blkid -o value -s PARTUUID "$DEVPATH"`
        if [ "$usb_info" == `uci get "$TNAMESPACE".uuid` ]; then
            usb_info=`blkid -o value -s LABEL "$DEVPATH" | grep '[^0-9a-zA-Z._ -]'`
            if [ "$usb_info" == "" ];then
                usb_info=`blkid -o value -s LABEL "$DEVPATH"`
                if [ "$usb_info" == "" ];then
                    echo "Label is empty"
                    #usb_info=`blkid -o value -s PARTUUID /dev/$DEV`
                    usb_info=`blkid -o value -s PARTUUID $DEVPATH`
                 else
                    echo "Valid label"
                 fi
             else
                echo "Invalid Label"
                #usb_info=`blkid -o value -s PARTUUID /dev/$DEV`
                usb_info=`blkid -o value -s PARTUUID $DEVPATH`
            fi
            if [ "$usb_info" == "" ];then
            	usb_info=`blkid -o value -s UUID $DEVPATH`
            fi
            uci set storage.disk$i.name="$usb_info"
            usb_info=`blkid -o value -s TYPE "$DEVPATH"`
            uci set storage.disk$i.fstype=$usb_info
            usb_info=`df "$TPATH" | grep "$DEVPATH" | awk '{ print $4}'`
            uci set storage.disk$i.capacity=$usb_info
            usb_info=`df "$TPATH" | grep "$DEVPATH" | awk '{ print $3}'`
            uci set storage.disk$i.usage=$usb_info
        else
            echo "storage_mount refresh: disk dis-match, usb remount" >> $TSMB_LOG_FIILE
            remove_storage
            add_storage
            exit
        fi
    done
    uci commit
 
}
case "$ACTION" in
        add | remount )
            remove_storage
            add_storage
        ;;
        remove)
            remove_storage
            clear_storage_config
        ;;
      refresh)
            refresh
         ;;
esac


