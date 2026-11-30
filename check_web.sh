#!/bin/bash
echo "=== $(date) ==="
CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8082)
echo "Port 8082 HTTP status: $CODE"
if [ "$CODE" != "200" ]; then
  echo "[ALERT] Port 8082 is not returning 200"
fi
