#!/bin/bash
# Extract publisher-all / producer-all profiles + production assets on the sandbox.
set -e
cd /root/xfer

echo "== verify sizes =="
declare -A WANT=(
  [publisher-all.tar]=94781440
  [producer-all.tar]=137308160
  [brain.tar]=28917760
  [reels-shared.tar]=37550080
  [flow-mcp.tar]=637532160
  [outevolved-lite.tar]=242606080
  [rvw-lite.tar]=123627520
)
fail=0
for f in "${!WANT[@]}"; do
  got=$(stat -c%s "$f" 2>/dev/null || echo 0)
  if [ "$got" != "${WANT[$f]}" ]; then echo "BAD $f got=$got want=${WANT[$f]}"; fail=1; else echo "OK  $f"; fi
done
[ $fail -eq 0 ] || { echo "SIZE_MISMATCH - abort"; exit 1; }

echo "== extract =="
mkdir -p /root/.hermes/profiles /root/Projects/reels
tar -C /root/.hermes/profiles -xf publisher-all.tar
tar -C /root/.hermes/profiles -xf producer-all.tar
tar -C /root -xf brain.tar
tar -C /root/Projects/reels -xf reels-shared.tar
tar -C /root/Projects/reels -xf outevolved-lite.tar
tar -C /root -xf rvw-lite.tar
tar -C /root -xf flow-mcp.tar

echo "== path compatibility (/home/emre -> /root) =="
mkdir -p /home/emre
[ -e /home/emre/Projects ] || ln -s /root/Projects /home/emre/Projects
[ -e /home/emre/brain ] || ln -s /root/brain /home/emre/brain
[ -e /home/emre/reels-visual-workflow ] || ln -s /root/reels-visual-workflow /home/emre/reels-visual-workflow
[ -e /home/emre/flow-mcp ] || ln -s /root/flow-mcp /home/emre/flow-mcp
chmod 600 /root/.hermes/profiles/publisher-all/.env /root/.hermes/profiles/producer-all/.env 2>/dev/null || true

echo "== layout =="
ls -d /root/.hermes/profiles/publisher-all /root/.hermes/profiles/producer-all
ls /root/Projects/reels
ls -l /home/emre | head
du -sh /root/.hermes/profiles/publisher-all /root/.hermes/profiles/producer-all /root/Projects/reels/outevolved /root/reels-visual-workflow /root/flow-mcp
echo EXTRACT_DONE
