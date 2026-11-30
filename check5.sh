#!/bin/bash
# Unlock flow profile, start CDP chrome, and diagnose one-shot hang. Usage: check5.sh <token> <base>
T="$1"; B="$2"
export PATH=/root/.local/bin:$PATH
{
  echo "== unlock flow profile =="
  rm -f /root/flow-mcp/.flow-profile/Singleton* 2>/dev/null; echo unlocked

  echo "== start chrome 9333 =="
  CHROME=/root/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome
  pkill -f "remote-debugging-port=9333" 2>/dev/null; sleep 1
  DISPLAY=:1 nohup "$CHROME" --no-sandbox --disable-dev-shm-usage \
    --remote-debugging-port=9333 --user-data-dir=/root/flow-mcp/.flow-profile \
    --no-first-run --no-default-browser-check about:blank >/root/chrome9333.log 2>&1 &
  sleep 10
  echo -n "cdp: "; curl -s --max-time 5 http://127.0.0.1:9333/json/version | tr -d '\n' | head -c 220; echo

  echo "== recent publisher logs =="
  LOG=$(ls -t /root/.hermes/profiles/publisher-all/logs/*.json 2>/dev/null | head -1)
  echo "log=$LOG"
  [ -n "$LOG" ] && tail -c 1200 "$LOG"

  echo "== publisher one-shot (400s, full output) =="
  timeout 400 hermes --profile publisher-all -z 'Reply with exactly: PONG' > /root/oneshot_pub.txt 2>&1
  echo "rc=$?"
  tr -d '\r' < /root/oneshot_pub.txt | grep -viE "1Password|^$" | tail -25
} > /root/diag5.txt 2>&1
curl -s -u "x:$T" -T /root/diag5.txt "$B/up/diag5.txt" && echo UPLOADED
