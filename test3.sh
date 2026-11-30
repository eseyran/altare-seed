#!/bin/bash
# One-shot smoke tests for both profiles. Usage: test3.sh <token> <base-url>
T="$1"; B="$2"
export PATH=/root/.local/bin:$PATH
{
  echo "== publisher-all one-shot =="
  cd /root/Projects/reels 2>/dev/null || cd /root
  timeout 180 hermes --profile publisher-all -z 'Reply with exactly: PONG' 2>&1 | tail -6
  echo "rc=$?"

  echo "== producer-all one-shot =="
  timeout 180 hermes --profile producer-all -z 'Reply with exactly: PONG' 2>&1 | tail -6
  echo "rc=$?"

  echo "== flow chrome stack =="
  pgrep -x Xvfb >/dev/null || (nohup Xvfb :1 -screen 0 1920x1080x24 >/root/xvfb.log 2>&1 &)
  sleep 2
  CHROME=/root/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome
  pgrep -f "remote-debugging-port=9333" >/dev/null || (DISPLAY=:1 nohup "$CHROME" --no-sandbox --disable-dev-shm-usage \
     --remote-debugging-port=9333 --user-data-dir=/root/flow-mcp/.flow-profile \
     --no-first-run --no-default-browser-check about:blank >/root/chrome9333.log 2>&1 &)
  sleep 8
  echo -n "cdp: "; curl -s --max-time 5 http://127.0.0.1:9333/json/version | head -c 200; echo
} > /root/diag3.txt 2>&1
curl -s -u "x:$T" -T /root/diag3.txt "$B/up/diag3.txt" && echo UPLOADED
