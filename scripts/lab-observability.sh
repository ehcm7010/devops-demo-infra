#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
CHART_VERSION="96.2.1"
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --version "${CHART_VERSION}" -n monitoring --create-namespace \
  -f observability/kube-prometheus-stack-values.yaml --wait --timeout 8m
kubectl apply -f observability/app-servicemonitor.yaml
kubectl apply -f observability/app-slo-rules.yaml
kubectl -n monitoring get pods
