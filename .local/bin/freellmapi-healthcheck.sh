#!/bin/bash
mkdir -p "$HOME/.local/share/freellmapi"
ts=$(date -Is)
resp=$(curl -s -m 10 http://127.0.0.1:3001/api/ping 2>/dev/null)
if echo "$resp" | grep -q '"status":"ok"'; then
  echo "$ts OK $resp" >> "$HOME/.local/share/freellmapi/health.log"
else
  echo "$ts DOWN resp=${resp:-none}" >> "$HOME/.local/share/freellmapi/health.log"
  exit 1
fi
