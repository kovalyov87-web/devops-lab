#!/bin/bash
CONTAINER_NAME="custom-nginx"
PORT="8082"
[ -f .env ] && set -a && . ./.env && set +a
PORT="${HOST_PORT:-8082}"
sleep 1
echo "=== $(date) ==="

if [ -z "$(docker ps --filter "name=^/${CONTAINER_NAME}" --quiet)" ]; then
 echo "[ALERT] Container ${CONTAINER_NAME} is not running"
 docker logs --tail 10 "${CONTAINER_NAME}" 2>/dev/null || true
 exit 1
fi

CODE=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:${PORT}")
echo "Port ${PORT} HTTP status: $CODE"

if [ "$CODE" != "200" ]; then
 echo "[ALERT] Port ${PORT} is not returning 200"
 exit 1
fi

echo "[OK] Service is healthy"
