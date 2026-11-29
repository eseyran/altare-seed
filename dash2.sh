#!/bin/bash
# Start the Hermes dashboard on the sandbox (tunnel already running).
set -u
export PATH=/root/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH
L="http://127.0.0.1:9119"
mkdir -p /root/.hermes/logs
HB=$(command -v hermes || ls /root/.local/bin/hermes 2>/dev/null)
echo "bin=$HB"
pkill -f 'hermes dashboard' 2>/dev/null
sleep 2
cd /root
nohup "$HB" dashboard --host 127.0.0.1 --port 9119 --no-open --skip-build >/root/.hermes/logs/dash.log 2>&1 &
sleep 35
echo "--- probes ---"
curl -s -o /dev/null -w "root=%{http_code}\n" "$L/"
curl -s -o /dev/null -w "login=%{http_code}\n" "$L/login"
echo -n "health: "; curl -s "$L/api/health" | head -c 200; echo
echo "--- log ---"
tail -8 /root/.hermes/logs/dash.log
echo "--- tunnel still up ---"
grep -c 'Registered tunnel connection' /root/cf.log
