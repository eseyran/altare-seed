#!/bin/bash
# Start publisher-all gateway in sandbox and test a one-shot. Usage: check6.sh <token> <base>
T="$1"; B="$2"
export PATH=/root/.local/bin:$PATH
{
  echo "== gateway list before =="
  timeout 30 hermes gateway list 2>&1 | tail -8

  echo "== start publisher gateway =="
  pkill -f "profile publisher-all gateway" 2>/dev/null
  nohup hermes --profile publisher-all gateway run > /root/gw_pub.log 2>&1 &
  sleep 50
  echo "-- gw log tail --"; tr -d '\r' < /root/gw_pub.log | tail -12

  echo "== one-shot =="
  timeout 200 hermes --profile publisher-all -z 'Reply with exactly: PONG' > /root/os_pub.txt 2>&1
  echo "rc=$?"; tr -d '\r' < /root/os_pub.txt | grep -viE "1Password|^$" | tail -12

  echo "== gw log tail2 =="; tr -d '\r' < /root/gw_pub.log | tail -8
} > /root/diag6.txt 2>&1
curl -s -u "x:$T" -T /root/diag6.txt "$B/up/diag6.txt" && echo UPLOADED
