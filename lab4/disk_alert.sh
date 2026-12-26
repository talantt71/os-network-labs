#!/bin/bash
limit=80
log=/var/log/disk_alert.log

df --output=pcent,target -x tmpfs -x devtmpfs -x iso9660 -x udf | tail -n +2 |
while read -r pcent target; do
    used=${pcent%\%}
    if (( used >= limit )); then
        msg="ВНИМАНИЕ: $target заполнен на $used%"
        echo "$(date '+%F %T') $msg" >> "$log"
        logger -t disk_alert "$msg"
        echo "$msg" | wall
    fi
done
