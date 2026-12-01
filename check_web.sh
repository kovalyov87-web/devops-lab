#!/bin/bash
CONTAINER_NAME="custom-nginx"
PORT="8082"

sleep 1
echo "=== $(date) ==="

if ! docker ps --filter "name=^/${CONTAINER_NAME}$" --format '{{.Name}}' | grep -q "^${CONTAINER_NAME}$"; then
  echo "[ALERT] Container ${CONTAINER_NAME} is not running"
  exit 1
fi

CODE=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:${PORT}")
echo "Port ${PORT} HTTP status: $CODE"

if [ "$CODE" != "200" ]; then
  echo "[ALERT] Port ${PORT} is not returning 200"
  exit 1
fi

echo "[OK] Service is healthy"
