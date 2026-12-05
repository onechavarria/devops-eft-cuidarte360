#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
: "${IMAGE_BASE:?ghcr.io/propietario/repositorio}" "${IMAGE_TAG:?SHA}" "${POSTGRES_PASSWORD:?}" "${JWT_SECRET:?}"
connect
k apply -f kubernetes/namespace.yaml
k -n "$NS" create secret generic app-secrets --from-literal=POSTGRES_USER=cuidarte --from-literal=POSTGRES_DB=cuidarte360 --from-literal=POSTGRES_PASSWORD="$POSTGRES_PASSWORD" --from-literal=JWT_SECRET="$JWT_SECRET" --dry-run=client -o yaml | k apply -f -
k -n "$NS" create configmap db-schema --from-file=sql/01-schema.sql --dry-run=client -o yaml | k apply -f -
k -n "$NS" apply -f kubernetes/postgres.yaml
k -n "$NS" rollout status deployment/postgres --timeout=5m
sed -e "s|IMAGE_USUARIOS|$IMAGE_BASE/usuarios:$IMAGE_TAG|g" -e "s|IMAGE_PACIENTES|$IMAGE_BASE/pacientes:$IMAGE_TAG|g" kubernetes/apps.yaml | k -n "$NS" apply -f -
k -n "$NS" apply -f istio/routing.yaml
for svc in usuarios pacientes; do k -n "$NS" rollout status deployment/$svc --timeout=5m; done
k -n "$NS" get pods,hpa,svc
