#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
connect
istioctl --context "$CLUSTER" install -f istio/install.yaml -y
k apply -f monitoring/prometheus/prometheus.yaml
k apply -f monitoring/kiali/kiali.yaml
# Metrics Server is needed for CPU HPA; provision via EKS add-on if available.
if ! k get apiservice v1beta1.metrics.k8s.io >/dev/null 2>&1; then
  aws eks create-addon --cluster-name "$CLUSTER" --region "$REGION" --addon-name metrics-server
  aws eks wait addon-active --cluster-name "$CLUSTER" --region "$REGION" --addon-name metrics-server
fi
k -n istio-system get pods,svc
