#!/usr/bin/env bash
set -euo pipefail
image=ghcr.io/khartsii/devops-ci-app
tag=${1:?Specify latest or full commit SHA}
port=${2:-5001}
name=${3:-ci-app}
if [[ "$tag" != latest && ! "$tag" =~ ^[0-9a-f]{40}$ ]]; then
  echo 'Expected latest or full lowercase SHA' >&2
  exit 2
fi
if docker container inspect "$name" >/dev/null 2>&1; then
  echo "Container $name already exists; refusing to replace it" >&2
  exit 2
fi
created=0
cleanup() {
  if [[ "$created" == 1 ]]; then
    docker logs "$name"
    docker rm -f "$name"
  fi
}
trap cleanup EXIT
printf 'VM architecture: '; uname -m
printf '\n$ docker pull %s:%s\n' "$image" "$tag"
docker pull "$image:$tag"
printf '\n$ docker run -d --name %s -p 127.0.0.1:%s:5000 %s:%s\n' "$name" "$port" "$image" "$tag"
docker run -d --name "$name" -p "127.0.0.1:$port:5000" "$image:$tag"
created=1
ready=0
for attempt in {1..15}; do
  if health=$(curl --fail --silent --show-error --max-time 2 "http://127.0.0.1:$port/health"); then
    ready=1
    break
  fi
  sleep 1
done
[[ "$ready" == 1 ]]
printf '\n$ curl --fail http://127.0.0.1:%s/health\n%s\n' "$port" "$health"
HEALTH_JSON="$health" python3 -c 'import json,os; assert json.loads(os.environ["HEALTH_JSON"]) == {"status":"ok"}'
printf '\n$ docker exec %s id\n' "$name"
docker exec "$name" id
[[ $(docker exec "$name" id -u) != 0 ]]
printf '\nImage platform and digest:\n'
docker image inspect "$image:$tag" --format '{{.Os}}/{{.Architecture}} {{json .RepoDigests}}'
printf '\nContainer logs and cleanup (image retained):\n'
