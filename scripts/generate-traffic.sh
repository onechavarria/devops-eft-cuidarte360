#!/usr/bin/env bash
set -euo pipefail
url=${1:-http://localhost:8080}
for i in $(seq 1 100); do curl -s -o /dev/null -w '%{http_code}\n' "$url/pacientes"; sleep 0.2; done
