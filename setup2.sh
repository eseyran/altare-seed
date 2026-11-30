#!/bin/bash
# Post-install fixes on the Altare sandbox. Usage: setup2.sh <token> <base-url>
T="$1"; B="$2"
{
  echo "== stale gateway locks =="
  find /root/.hermes/profiles -maxdepth 2 -name '*lock*' -o -maxdepth 2 -name '*.pid' 2>/dev/null | head -20
  find /root/.hermes/profiles -maxdepth 2 \( -name '*lock*' -o -name '*.pid' \) -delete 2>/dev/null
  echo "removed"

  echo "== extra tools =="
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq jq xvfb > /root/apt2.log 2>&1
  command -v jq Xvfb

  echo "== chromium path =="
  CHROME=$(find /root/.cache/ms-playwright/chromium-1254 -maxdepth 2 -name chrome -type f | head -1)
  echo "CHROME=$CHROME"

  echo "== patch producer config (chrome path + cdp port) =="
  CFG=/root/.hermes/profiles/producer-all/config.yaml
  cp "$CFG" "$CFG.bak-altare"
  CHROME="$CHROME" python3 - <<'PY'
import os, re
cfg = "/root/.hermes/profiles/producer-all/config.yaml"
p = open(cfg).read()
chrome = os.environ["CHROME"]
p2 = re.sub(r"(FLOW_CHROME_PATH:\s*).*", r"\g<1>" + chrome, p)
open(cfg, "w").write(p2)
print("patched" if p2 != p else "unchanged")
PY
  grep -n -A8 "google-flow:" "$CFG" | head -14

  echo "== profiles after =="
  export PATH=/root/.local/bin:$PATH
  timeout 40 hermes profile list 2>&1 | head -12
} > /root/diag2.txt 2>&1
curl -s -u "x:$T" -T /root/diag2.txt "$B/up/diag2.txt" && echo UPLOADED
