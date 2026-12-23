#!/usr/bin/env bash
set -euo pipefail
ARGOCD_VERSION="v3.6.3"
SEALED_SECRETS_CHART_VERSION="2.22.0"
SEALED_SECRETS_KEY="${HOME}/.config/devops-demo/sealed-secrets-key.yaml"
if [[ ! -f "${SEALED_SECRETS_KEY}" ]]; then
  echo "Falta la clave de Sealed Secrets: ${SEALED_SECRETS_KEY}" >&2
  exit 1
fi
k3d cluster create demo --agents 1 -p "8080:80@loadbalancer"
kubectl create namespace argocd
kubectl apply -n argocd --server-side --force-conflicts -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"
kubectl -n argocd rollout status deployment/argocd-server --timeout=180s
kubectl -n argocd rollout status deployment/argocd-repo-server --timeout=180s
kubectl -n argocd rollout status deployment/argocd-applicationset-controller --timeout=180s
kubectl create namespace sealed-secrets
kubectl label namespace sealed-secrets pod-security.kubernetes.io/enforce=restricted
kubectl apply -f "${SEALED_SECRETS_KEY}"
helm repo add sealed-secrets https://bitnami.github.io/sealed-secrets
helm repo update sealed-secrets
helm upgrade --install sealed-secrets sealed-secrets/sealed-secrets --namespace sealed-secrets --version "${SEALED_SECRETS_CHART_VERSION}" --set fullnameOverride=sealed-secrets-controller --wait --timeout 3m
kubectl apply -f "$(dirname "$0")/../argocd/"
for ns in dev staging prod; do
  echo "Esperando a que Argo CD despliegue la app en ${ns}..."
  until kubectl -n "${ns}" rollout status deployment/app --timeout=10s 2>/dev/null; do sleep 5; done
done
for ns in dev staging prod; do
  kubectl -n "${ns}" get pods
done