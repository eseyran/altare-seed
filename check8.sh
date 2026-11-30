#!/bin/bash
# Prove the publisher-all profile produced a real assistant turn. Usage: check8.sh <token> <base>
T="$1"; B="$2"
python3 - <<'PY' > /root/diag8.txt 2>&1
import glob, json, os
for prof in ("publisher-all", "producer-all"):
    d = f"/root/.hermes/profiles/{prof}/sessions"
    files = sorted(glob.glob(d + "/**/*.json", recursive=True), key=os.path.getmtime, reverse=True)[:3]
    print(f"== {prof} ==", len(files), "recent session files")
    for f in files[:1]:
        try:
            data = json.load(open(f))
        except Exception as e:
            print(" unreadable", f, e); continue
        msgs = data.get("messages") or []
        print(" file:", os.path.basename(f), "msgs:", len(msgs))
        for m in msgs[-4:]:
            role = m.get("role")
            c = m.get("content")
            if isinstance(c, list):
                c = " ".join(x.get("text", "") for x in c if isinstance(x, dict))
            print(f"  [{role}] {str(c)[:300]}")
PY
curl -s -u "x:$T" -T /root/diag8.txt "$B/up/diag8.txt" && echo UPLOADED
