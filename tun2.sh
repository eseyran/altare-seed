#!/bin/bash
# Test outbound Cloudflare quick tunnel from inside the sandbox.
set -u
if [ ! -x /root/cf ]; then
  curl -fsSL -o /root/cf https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 && chmod +x /root/cf
fi
pkill -f 'http.server 8080' 2>/dev/null
cd /root && nohup python3 -m http.server 8080 >/tmp/w.log 2>&1 &
sleep 2
pkill -f 'cf tunnel' 2>/dev/null
sleep 1
nohup /root/cf tunnel --url http://127.0.0.1:8080 --no-autoupdate >/root/cf.log 2>&1 &
for i in $(seq 1 20); do
  U=$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' /root/cf.log | tail -1)
  [ -n "$U" ] && break
  sleep 5
done
echo "URL=$U"
tail -3 /root/cf.log
