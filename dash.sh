#!/bin/bash
# Start Hermes dashboard on the sandbox + Cloudflare quick tunnel, and pin public_url.
set -u
L="http://127.0.0.1:9119"
mkdir -p /root/.hermes/logs

pkill -f 'http.server 8080' 2>/dev/null
pkill -f 'cf tunnel' 2>/dev/null
pkill -f 'hermes dashboard' 2>/dev/null
sleep 2

nohup /root/cf tunnel --url "$L" --no-autoupdate >/root/cf.log 2>&1 &
U=""
for i in $(seq 1 24); do
  U=$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' /root/cf.log | tail -1)
  [ -n "$U" ] && break
  sleep 5
done
echo "URL=$U"

python3 - "$U" <<'EOF'
import sys, re
u = sys.argv[1]
p = '/root/.hermes/config.yaml'
s = open(p).read()
if re.search(r'(?m)^\s+public_url:', s):
    s = re.sub(r'(?m)^(\s+public_url:).*$', r'\1 ' + u, s, count=1)
else:
    s = s.replace('dashboard:', 'dashboard:\n  public_url: ' + u, 1)
open(p, 'w').write(s)
print('public_url ->', u)
EOF

cd /root
nohup hermes dashboard --host 127.0.0.1 --port 9119 --no-open --skip-build >/root/.hermes/logs/dash.log 2>&1 &
sleep 30

echo "--- local probes ---"
curl -s -o /dev/null -w "root=%{http_code}\n" "$L/"
curl -s -o /dev/null -w "login=%{http_code}\n" "$L/login"
curl -s "$L/api/health" | head -c 300; echo
echo "--- dash log ---"
tail -6 /root/.hermes/logs/dash.log
echo "--- listeners ---"
ss -ltnp 2>/dev/null | grep -E '9119|8080|26567'
