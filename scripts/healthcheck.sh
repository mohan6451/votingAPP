#!/bin/bash

set -euo pipefail
trap 'echo "Error: script failed at line $LINENO" >&2' ERR

url=("http://localhost:8080" "http://localhost:8081")
fail=0

for u in "${url[@]}"; do
    code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$u" || true)
    if [[ "$code" == "200" ]]; then echo "OK $u"; else echo "FAIL $u ($code)"; fail=1; fi  2>&1 | tee -a "$logfile"

done
exit "$fail"
