#!/bin/bash
echo "=== $(date) ==="
curl -I -s http://localhost | head -n 1
systemctl is-active nginx
