#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

ORIGEN="${1:?Uso: promote.sh <origen> <destino>}"
DESTINO="${2:?Uso: promote.sh <origen> <destino>}"

case "${ORIGEN}->${DESTINO}" in
  "dev->staging"|"staging->prod") ;;
  *) echo "Promoción no permitida: ${ORIGEN} -> ${DESTINO}" >&2; exit 1 ;;
esac

DIGEST="$(grep -oE 'sha256:[0-9a-f]{64}' "kubernetes/overlays/${ORIGEN}/kustomization.yaml" | head -n1)"
[ -n "${DIGEST}" ] || { echo "No se encontró un digest en ${ORIGEN}" >&2; exit 1; }

sed -i "s|digest: sha256:.*|digest: ${DIGEST}|" "kubernetes/overlays/${DESTINO}/kustomization.yaml"
echo "Promovido ${DIGEST} de ${ORIGEN} a ${DESTINO}"