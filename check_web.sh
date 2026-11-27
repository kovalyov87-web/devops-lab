#!/bin/bash
echo "=== $(date) ==="
curl -I -s http://localhost | head -n 1
STATUS=$(systemctl is-active nginx)
echo "$STATUS"
if [ "$STATUS" != "active" ]; then
  echo "[ALERT] nginx is $STATUS, trying restart"
  systemctl restart nginx
fi
