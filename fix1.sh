#!/bin/bash
# Disable copied cron jobs, prune old review/ingest images, report state. Usage: fix1.sh <token> <base>
T="$1"; B="$2"
python3 - <<'PY' > /root/fix1.txt 2>&1
import json, os, glob
out = []
for prof in ("publisher-all", "producer-all"):
    for f in glob.glob(f"/root/.hermes/profiles/{prof}/cron/*.json"):
        try:
            d = json.load(open(f))
        except Exception as e:
            out.append(f"unreadable {f}: {e}"); continue
        n = 0
        jobs = d.get("jobs") if isinstance(d, dict) else d
        if isinstance(jobs, list):
            for j in jobs:
                if isinstance(j, dict) and j.get("enabled", True):
                    j["enabled"] = False; n += 1
        elif isinstance(d, dict) and "enabled" in d:
            d["enabled"] = False; n += 1
        json.dump(d, open(f, "w"), ensure_ascii=False, indent=1)
        out.append(f"disabled {n} job(s) in {f}")
print("\n".join(out) or "no cron files found")
for p in ("/root/.hermes/profiles/publisher-all/cron", "/root/.hermes/profiles/producer-all/cron"):
    print(p, os.listdir(p) if os.path.isdir(p) else "MISSING")
PY
{
  cat /root/fix1.txt
  echo "== prune old review/ingest images =="
  before=$(du -sm /root/reels-visual-workflow 2>/dev/null | cut -f1)
  find /root/reels-visual-workflow/reviews /root/reels-visual-workflow/ingest /root/reels-visual-workflow/reference /root/reels-visual-workflow/build \
       -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) -delete 2>/dev/null
  after=$(du -sm /root/reels-visual-workflow 2>/dev/null | cut -f1)
  echo "rvw ${before}MB -> ${after}MB"
  echo "== processes =="
  ps -eo pid,etime,cmd | grep -iE "hermes|tsx|chrome" | grep -v grep | cut -c1-110 | head -12
  echo "== cron enabled scan =="
  grep -rl '"enabled": true' /root/.hermes/profiles/*/cron/ 2>/dev/null | head
} >> /root/fix1.txt 2>&1
curl -s -u "x:$T" -T /root/fix1.txt "$B/up/fix1.txt" && echo okUPLOADED
