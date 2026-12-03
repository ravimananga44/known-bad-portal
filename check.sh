#!/usr/bin/env bash
# Counts where the fake database password can be found once the stack is running.
PW="Portal-Fake-Pass-4821"
mkdir -p reports; OUT=reports/exposure.txt; : > "$OUT"
APP=$(docker compose ps -q app); DB=$(docker compose ps -q db)
check() { local n="$1"; shift; if "$@" 2>/dev/null | grep -aq "$PW"; then r="EXPOSED"; else r="not found"; fi; printf "%-40s %s\n" "$n" "$r" | tee -a "$OUT"; }
echo "Exposure check: $(date -u)" | tee -a "$OUT"
check "1. Compose file in repo"        cat docker-compose.yml
check "2. docker compose config"       docker compose config
check "3. docker inspect (app)"        docker inspect "$APP"
check "4. docker inspect (db)"         docker inspect "$DB"
check "5. env inside app container"    docker exec "$APP" env
check "6. container logs"              docker compose logs
check "7. any file in the repo"        grep -r --exclude-dir=.git --exclude-dir=reports . -e "$PW"
echo "Exposure points: $(grep -c EXPOSED "$OUT")" | tee -a "$OUT"
