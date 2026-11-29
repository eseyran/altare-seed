#!/bin/bash
# Resumable pull of the lean Altare bundle. Usage: transfer3.sh <base-url> <token>
BASE="$1"
PASS="$2"
DEST=/root/xfer
mkdir -p "$DEST"
FILES="flow-mcp.tar outevolved-lite.tar rvw-lite.tar"
for f in $FILES; do
  for attempt in 1 2 3 4 5 6; do
    curl -fsS --retry 3 --retry-delay 5 -u "x:$PASS" -C - -o "$DEST/$f" "$BASE/$f" && break
    echo "retry $attempt $f"; sleep 5
  done
  echo "GOT $f $(stat -c%s "$DEST/$f" 2>/dev/null || echo 0)"
done
echo XFER_DONE
df -h / | tail -1
