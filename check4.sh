#!/bin/bash
# Precise smoke test: stdout only. Usage: check4.sh <token> <base-url>
T="$1"; B="$2"
export PATH=/root/.local/bin:$PATH
{
  echo "== publisher-all =="
  timeout 200 hermes --profile publisher-all -z 'Reply with exactly: PONG' 2>/dev/null | tr -d '\r' | grep -v '^$' | tail -3
  echo "rc=${PIPESTATUS[0]}"

  echo "== producer-all =="
  timeout 200 hermes --profile producer-all -z 'Reply with exactly: PONG' 2>/dev/null | tr -d '\r' | grep -v '^$' | tail -3
  echo "rc=${PIPESTATUS[0]}"

  echo "== chrome log =="
  tail -6 /root/chrome9333.log 2>/dev/null
  echo "== x11 =="; ls /tmp/.X11-unix 2>/dev/null
  echo "== xvfb log =="; tail -3 /root/xvfb.log 2>/dev/null
} > /root/diag4.txt 2>&1
curl -s -u "x:$T" -T /root/diag4.txt "$B/up/diag4.txt" && echo UPLOADED
