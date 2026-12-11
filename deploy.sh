set -euo pipefail
image=${1:?image required}
case "$image" in
    *[!a-zA-Z0-9_./:@-]*) printf 'Invalid image reference\n' >&2; exit 2 ;;
esac
name=cloud-hw11-app
candidate=cloud-hw11-candidate
port=${APP_PORT:-18080}
pull=${PULL_IMAGE:-1}
if [ "$pull" = 1 ]; then docker pull "$image"; fi
old=$(docker inspect --format '{{.Config.Image}}' "$name" 2>/dev/null || true)
cleanup() { docker rm -f "$candidate" >/dev/null 2>&1 || true; }
trap cleanup EXIT
cleanup
docker run -d --name "$candidate" -e FAIL_HEALTH="${FAIL_HEALTH:-0}" "$image"
healthy=0
for attempt in $(seq 1 20); do
    state=$(docker inspect --format '{{.State.Health.Status}}' "$candidate")
    printf 'candidate check %s: %s\n' "$attempt" "$state"
    if [ "$state" = healthy ]; then healthy=1; break; fi
    if [ "$state" = unhealthy ]; then break; fi
    sleep 2
done
if [ "$healthy" != 1 ]; then
    docker logs "$candidate"
    printf 'Candidate rejected; previous container retained\n' >&2
    exit 1
fi
docker rm -f "$name" >/dev/null 2>&1 || true
if docker run -d --name "$name" --restart unless-stopped -p "127.0.0.1:$port:5000" "$image"; then
    for attempt in $(seq 1 20); do
        if curl --fail --silent "http://127.0.0.1:$port/health"; then
            printf '\nDeployment healthy: %s\n' "$image"
            exit 0
        fi
        sleep 2
    done
fi
docker logs "$name" 2>/dev/null || true
docker rm -f "$name" >/dev/null 2>&1 || true
if [ -n "$old" ]; then
    docker run -d --name "$name" --restart unless-stopped -p "127.0.0.1:$port:5000" "$old"
    for attempt in $(seq 1 20); do
        if curl --fail --silent "http://127.0.0.1:$port/health"; then
            printf '\nRollback healthy: %s\n' "$old"
            exit 1
        fi
        sleep 2
    done
    printf 'Rollback health check failed\n' >&2
fi
exit 1
