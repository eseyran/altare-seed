#!/bin/bash
# Sandbox inventory; uploads the report. Usage: diag.sh <token> <base-url>
T="$1"; B="$2"
{
  echo "== date =="; date
  echo "== profiles =="; ls /root/.hermes/profiles
  echo "== hermes profile list =="; export PATH=/root/.local/bin:$PATH; timeout 40 hermes profile list 2>&1 | head -20
  echo "== bins =="; for b in node npx ffmpeg ffprobe git curl jq; do printf "%s=" "$b"; command -v "$b" || echo MISSING; done
  echo "== node/npm =="; node -v 2>&1; npm -v 2>&1
  echo "== playwright =="; ls /root/.cache/ms-playwright 2>/dev/null || echo none; tail -3 /root/pw.log 2>/dev/null
  echo "== sizes =="; du -sh /root/.hermes/profiles/publisher-all /root/.hermes/profiles/producer-all /root/Projects/reels/outevolved /root/reels-visual-workflow /root/flow-mcp 2>/dev/null
  echo "== publisher env keys =="; sed 's/=.*//' /root/.hermes/profiles/publisher-all/.env | sort
  echo "== producer env keys =="; sed 's/=.*//' /root/.hermes/profiles/producer-all/.env | sort
  echo "== symlinks =="; ls -l /home/emre | sed -n '1,12p'
  echo "== disk =="; df -h / | tail -1
} > /root/diag.txt 2>&1
curl -s -u "x:$T" -T /root/diag.txt "$B/up/diag.txt" && echo UPLOADED
