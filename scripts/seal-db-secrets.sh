#!/usr/bin/env bash
# Genera una contraseña por ambiente y la guarda cifrada
set -euo pipefail
cd "$(dirname "$0")/.."

for ns in dev staging prod; do
  password="$(openssl rand -hex 24)"
  kubectl create secret generic db-credentials \
    --namespace "${ns}" \
    --from-literal=POSTGRES_USER=demo \
    --from-literal=POSTGRES_PASSWORD="${password}" \
    --dry-run=client -o yaml |
    kubeseal --controller-namespace sealed-secrets --format yaml \
    > "kubernetes/overlays/${ns}/db-sealedsecret.yaml"
  echo "Creado el SealedSecret de ${ns}"
done