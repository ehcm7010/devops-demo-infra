
#!/usr/bin/env bash
set -euo pipefail
ARGOCD_VERSION="v3.6.3"
k3d cluster create demo --agents 1 -p "8080:80@loadbalancer"
kubectl create namespace argocd
kubectl apply -n argocd --server-side --force-conflicts -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"
kubectl -n argocd rollout status deployment/argocd-server --timeout=180s
kubectl -n argocd rollout status deployment/argocd-repo-server --timeout=180s
kubectl -n argocd rollout status deployment/argocd-applicationset-controller --timeout=180s
kubectl apply -f "$(dirname "$0")/../argocd/"
for ns in dev staging prod; do
  echo "Esperando a que Argo CD despliegue la app en ${ns}..."
  until kubectl -n "${ns}" rollout status deployment/app --timeout=10s 2>/dev/null; do sleep 5; done
done
for ns in dev staging prod; do
  kubectl -n "${ns}" get pods
done