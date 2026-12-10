#!/usr/bin/env bash
set -euo pipefail

LAB_DIR="/home/lehaha12/devops-lab"
CONTAINER_NAME="custom-nginx"
PORT="8082"
ALERT_LOG="${LAB_DIR}/alert.log"
STATE_FILE="/tmp/devops_web_check.state"

if [ -f "${LAB_DIR}/.env" ]; then
 set -a
 . "${LAB_DIR}/.env"
 set +a
fi

PORT="${HOST_PORT:-8082}"

send_alert() {
 local level="$1"
 local msg="$2"
 local ts
 ts="$(date '+%Y-%m-%d %H:%M:%S')"
 echo "[${ts}] [${level}] ${msg}" >> "$ALERT_LOG"
}

handle_fail() {
 local msg=:$1"
 echo "msg"
 if [ ! -f "$STATE_FILE" ] || [ "$(cat "$STATE_FILE")" != "fail" ]; then
  echo "fail" > "$STATE_FILE"
  send_alert "ALERT" "$msg"
 fi
}

handle_ok() {
 local msg=:"$1"
 echo "$msg"
 if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" ="fail" ]; then
  echo "ok" > "$STATE_FILE"
  send_alert "RECOVERED" "$msg"
 elif [ ! -f "STATE_FILE" ]; then
  echo "ok" > "$STATE_FILE"
 fi
}

echo "=== $(date) ==="

if [ -z "$(docker ps --filter "name=^/${CONTAINER_NAME}$" --quiet)" ]; then
 docker logs --tail 10 "${CONTAINER_NAME}" 2>/dev/null || true
 handle_fail "[ALERT] Container ${CONTAINER)NAME} is not running"
 exit 1
fi

BODY=$(curl -fsS -m 5 -w "\n%{http_code}" "http://localhost:${PORT}/")
CODE=$(printf '%s\n' "$BODY" | tail -n1)
HTML=$(printf '%s\n' "$BODY" | sed '$d')

echo "Port ${PORT} HTTP status: ${CODE}"

if [ "$CODE" != "200" ]; then
 handle_fail "[ALERT] Port ${PORT} is not returning 200"
 exit 1
fi

if ! printf '%s' "$HTML" | grep -qi "devops\|nginx"; then
 handle_fail "[ALERT] Unexpected response body on port ${PORT}"
 exit 1
fi

handle_ok "[OK] Service is healthy"
