#!/bin/bash
# Fetch the encrypted Hermes profile bundle and install it into /root/.hermes.
# Usage: bash seed.sh <passphrase>
set -eu
PASS="${1:?passphrase required}"
BASE="https://raw.githubusercontent.com/eseyran/altare-seed/main"
cd /tmp
rm -f p.00 p.01 p.02 p.03 p.04
for i in 00 01 02 03 04; do
  curl -fsSL "$BASE/seed/part.$i" -o "/tmp/p.$i" || { echo "FETCH_FAIL $i"; exit 1; }
done
cat /tmp/p.0[0-4] | base64 -d > /tmp/b.enc
openssl enc -d -aes-256-cbc -pbkdf2 -iter 100000 -in /tmp/b.enc -out /tmp/b.tar.gz -pass pass:"$PASS" || { echo "DECRYPT_FAIL"; exit 1; }
rm -rf /root/seed && mkdir -p /root/seed
tar xzf /tmp/b.tar.gz -C /root/seed
S=/root/seed/dot-hermes
mkdir -p /root/.hermes/memories /root/.hermes/skills /root/.hermes/plugins
cp -a "$S/skills/." /root/.hermes/skills/
cp -a "$S/plugins/." /root/.hermes/plugins/
cp -a "$S/memories/." /root/.hermes/memories/
cp -a "$S/SOUL.md" /root/.hermes/SOUL.md
cp -a "$S/config.yaml" /root/.hermes/config.yaml
cp -a "$S/.env" /root/.hermes/.env
chmod 600 /root/.hermes/.env
rm -f /tmp/p.00 /tmp/p.01 /tmp/p.02 /tmp/p.03 /tmp/p.04 /tmp/b.enc /tmp/b.tar.gz
echo SEED_DONE
du -sh /root/.hermes/skills /root/.hermes/plugins 2>/dev/null
ls -la /root/.hermes | head -20
