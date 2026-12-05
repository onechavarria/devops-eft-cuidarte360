#!/usr/bin/env bash
set -euo pipefail
u=${USUARIOS_URL:-http://localhost:4444}
p=${PACIENTES_URL:-http://localhost:4445}
for url in "$u" "$p"; do curl -fsS "$url/health" | grep -q 'ok'; done
code=$(curl -sS -o /dev/null -w '%{http_code}' "$p/pacientes")
[[ "$code" == 401 ]]
code=$(curl -sS -o /dev/null -w '%{http_code}' -H 'Content-Type: application/json' -d '{}' "$u/autenticacion/registro")
[[ "$code" == 400 ]]
echo 'Aceptación básica OK'
