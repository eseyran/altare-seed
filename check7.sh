#!/bin/bash
# Compare default vs publisher one-shot; inspect gateway logs. Usage: check7.sh <token> <base>
T="$1"; B="$2"
export PATH=/root/.local/bin:$PATH
{
  echo "== default one-shot =="
  timeout 120 hermes -z 'Reply with exactly: PONG' > /root/os_def.txt 2>&1; echo "rc=$?"
  tr -d '\r' < /root/os_def.txt | grep -viE "1Password|^$" | tail -6

  echo "== profile logs =="
  ls -t /root/.hermes/profiles/publisher-all/logs 2>/dev/null | head -3
  L=$(ls -t /root/.hermes/profiles/publisher-all/logs/* 2>/dev/null | head -1); echo "L=$L"
  [ -n "$L" ] && tail -c 800 "$L"

  echo "== main logs =="
  ls -t /root/.hermes/logs/*.log 2>/dev/null | head -3
  M=$(ls -t /root/.hermes/logs/*.log 2>/dev/null | head -1); echo "M=$M"
  [ -n "$M" ] && tail -c 2000 "$M" | tr -d '\r'

  echo "== mcp children =="
  ps -eo pid,etime,cmd | grep -E "tsx|mcp" | grep -v grep | cut -c1-120 | head -8
} > /root/diag7.txt 2>&1
curl -s -u "x:$T" -T /root/diag7.txt "$B/up/diag7.txt" && echo UPLOADED
