name=$(cat /proc/mtd |grep Devinfo |cut -d ":" -f 1)
dd if=/dev/$name of=/tmp/devinfo.txt bs=512 count=4
