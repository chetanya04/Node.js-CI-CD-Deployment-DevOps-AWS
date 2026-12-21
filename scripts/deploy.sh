#!/usr/bin/env bash
set -euo pipefail

if [ "${LOCAL_TEST:-0}" != "1" ]; then
  REGISTRY="${IMAGE%%/*}"
  aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "$REGISTRY"
  docker pull "$IMAGE"
fi

PREV=$(docker inspect -f '{{.Config.Image}}' node-api 2>/dev/null || true)
docker rm -f node-api 2>/dev/null || true
docker run -d --name node-api --restart unless-stopped -p 5000:8000 "$IMAGE"

for i in {1..10}; do
  if curl -fs http://localhost:5000/health; then echo " healthy"; exit 0; fi
  sleep 3
done

echo "Health check failed, rolling back to ${PREV:-nothing}"
docker rm -f node-api
[ -n "$PREV" ] && docker run -d --name node-api --restart unless-stopped -p 5000:8000 "$PREV"
exit 1
