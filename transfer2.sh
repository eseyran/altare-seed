#!/bin/bash
# Resumable pull of the Altare transfer bundle. Usage: transfer2.sh <base-url> <token>
BASE="$1"
PASS="$2"
DEST=/root/xfer
mkdir -p "$DEST"
FILES="publisher-all.tar producer-all.tar brain.tar reels-shared.tar flow-mcp.tar reels-visual-workflow.tar outevolved.tar"
for f in $FILES; do
  for attempt in 1 2 3 4 5; do
    curl -fsS --retry 3 --retry-delay 5 -u "x:$PASS" -C - -o "$DEST/$f" "$BASE/$f" && break
    echo "retry $attempt $f"; sleep 5
  done
  echo "GOT $f $(stat -c%s "$DEST/$f" 2>/dev/null || echo 0)"
done
echo XFER_DONE
df -h / | tail -1
