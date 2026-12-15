#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

PROM_CHART_VERSION="96.2.1"
LOKI_CHART_VERSION="7.7.0"
ALLOY_CHART_VERSION="1.16.1"

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --version "${PROM_CHART_VERSION}" -n monitoring --create-namespace \
  -f observability/kube-prometheus-stack-values.yaml --wait --timeout 8m

kubectl apply -f observability/app-servicemonitor.yaml
kubectl apply -f observability/app-slo-rules.yaml

helm upgrade --install loki grafana/loki \
  --version "${LOKI_CHART_VERSION}" -n monitoring \
  -f observability/loki-values.yaml --wait --timeout 5m
helm upgrade --install alloy grafana/alloy \
  --version "${ALLOY_CHART_VERSION}" -n monitoring \
  -f observability/alloy-values.yaml --wait --timeout 5m
kubectl apply -f observability/loki-datasource.yaml
kubectl apply --server-side -f observability/app-dashboard.yaml

kubectl -n monitoring get pods
