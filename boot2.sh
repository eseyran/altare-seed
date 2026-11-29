#!/bin/bash
# Sandbox boot: Hermes dashboard + outbound Cloudflare quick tunnel.
# Wired into Altare's startup command.
export PATH=/root/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH
L="http://127.0.0.1:9119"
mkdir -p /root/.hermes/logs

if [ ! -x /root/cf ]; then
  curl -fsSL -o /root/cf https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64
  chmod +x /root/cf
fi

pkill -f 'cf tunnel' 2>/dev/null
pkill -f 'hermes dashboard' 2>/dev/null
sleep 2

nohup /root/cf tunnel --url "$L" --no-autoupdate >/root/cf.log 2>&1 &
U=""
for i in $(seq 1 30); do
  U=$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' /root/cf.log | tail -1)
  [ -n "$U" ] && break
  sleep 5
done
echo "TUNNEL=$U"
echo "$U" > /root/.hermes/tunnel_url

python3 - "$U" <<'EOF'
import sys, re
u = sys.argv[1]
if not u:
    sys.exit("no tunnel url")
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
nohup /root/.local/bin/hermes dashboard --host 127.0.0.1 --port 9119 --no-open --skip-build >>/root/.hermes/logs/dash.log 2>&1 &
sleep 45
curl -s -o /dev/null -w "local_root=%{http_code}\n" "$L/"
echo BOOT_DONE
tail -3 /root/.hermes/logs/dash.log
