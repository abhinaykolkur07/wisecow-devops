#!/usr/bin/env bash
CPU_LIMIT=${CPU_LIMIT:-80}
MEM_LIMIT=${MEM_LIMIT:-80}
DISK_LIMIT=${DISK_LIMIT:-80}
PROC_LIMIT=${PROC_LIMIT:-300}

check() {
    if [ "$2" -gt "$3" ]; then
        echo "$(date '+%F %T') ALERT $1 is $2 (limit $3)"
    else
        echo "$(date '+%F %T') OK $1 is $2"
    fi | tee -a system_health.log
}

cpu() {
    read -r _ a b c d e f g h _ < /proc/stat
    t1=$((a+b+c+d+e+f+g+h)); i1=$((d+e))
    sleep 1
    read -r _ a b c d e f g h _ < /proc/stat
    t2=$((a+b+c+d+e+f+g+h)); i2=$((d+e))
    echo $((100 * (t2-t1 - (i2-i1)) / (t2-t1)))
}

check "CPU %" "$(cpu)" "$CPU_LIMIT"
check "Memory %" "$(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{printf "%d", (t-a)*100/t}' /proc/meminfo)" "$MEM_LIMIT"
check "Disk %" "$(df -P / | awk 'NR==2{sub("%",""); print $5}')" "$DISK_LIMIT"
check "Processes" "$(ps -e --no-headers | wc -l)" "$PROC_LIMIT"