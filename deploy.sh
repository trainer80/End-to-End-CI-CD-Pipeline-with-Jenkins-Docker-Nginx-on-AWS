#!/usr/bin/env bash
# Blue-green: start new container on the free port, check health, switch Nginx.
set -euo pipefail
IMAGE="$1"
INC=/etc/nginx/upstream-app.inc
if grep -q 8001 "$INC" 2>/dev/null; then NEW=green PORT=8002 OLD=blue; else NEW=blue PORT=8001 OLD=green; fi
docker rm -f "app-$NEW" 2>/dev/null || true
docker run -d --name "app-$NEW" --restart unless-stopped -p "127.0.0.1:$PORT:8000" "$IMAGE"
for i in $(seq 1 15); do
  if curl -fs "http://127.0.0.1:$PORT/" >/dev/null; then
    echo "proxy_pass http://127.0.0.1:$PORT;" | sudo tee "$INC" >/dev/null
    sudo nginx -t && sudo nginx -s reload
    docker rm -f "app-$OLD" 2>/dev/null || true
    echo "Deployed $NEW on $PORT"; exit 0
  fi
  sleep 2
done
echo "Health check failed, old version stays live"; docker rm -f "app-$NEW"; exit 1
