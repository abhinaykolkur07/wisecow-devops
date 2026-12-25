#!/usr/bin/env bash
[ -n "$1" ] || { echo "Usage: $0 URL"; exit 2; }
opts=(-s -o /dev/null -w '%{http_code}' --max-time 5)
[ "${INSECURE:-0}" = "1" ] && opts+=(-k)

code=$(curl "${opts[@]}" "$1")
if [[ $code =~ ^[23] ]]; then status=UP; result=0; else status=DOWN; result=1; fi

echo "$(date '+%F %T') $status $1 (HTTP $code)" | tee -a app_health.log
exit $result