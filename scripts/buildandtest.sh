#!/bin/bash

set -euo pipefail
trap 'echo "Error: Script failed at line $LINENO"; exit 1' ERR

logfile="/d/votingApp/votingAPP/logs/$0_$(date +%Y-%m-%d_%H-%M-%S).log"
build_dir="/d/votingApp/votingAPP"
mkdir -p "$(dirname "$logfile")"

log() { 
    echo "[[$(date '+%Y-%m-%d %H:%M:%S')]] $*" | tee -a "$logfile" 
    }

service=("vote" "result" "worker")

for s in "${service[@]}";do
    log "building $s..."
    docker build -t "myapp-$s:v1" "$build_dir/$s" >> "$logfile" 2>&1
done

log "starting containers with docker compose"

docker compose up -d >> "$logfile" 2>&1 

sleep 10

log "running healthchecks..."

source "/d/votingApp/votingAPP/scripts/healthcheck.sh" 2>&1 | tee -a "$logfile"

log "all good!"