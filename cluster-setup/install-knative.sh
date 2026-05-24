#!/usr/bin/env bash
set -euo pipefail

# Installs Knative Serving + Kourier on an EKS cluster.
# Prerequisites: helm, kubectl configured for target cluster.
# Usage: ./install-knative.sh

KNATIVE_VERSION="1.22.0"

echo "=== Adding Knative Helm repo ==="
helm repo add knative https://knative.github.io/operator 2>/dev/null || true
helm repo update knative

echo "=== Installing Knative Serving operator via Helm ==="
helm upgrade --install knative-operator \
  knative/knative-operator \
  --version "v${KNATIVE_VERSION}" \
  --namespace knative-operator \
  --create-namespace \
  --wait

echo "=== Creating knative-serving namespace ==="
kubectl create namespace functional --dry-run=client -o yaml | kubectl apply -f -

echo "=== Configuring Knative Serving (Kourier ingress, ClusterIP) ==="
kubectl apply -f - <<'EOF'
apiVersion: operator.knative.dev/v1beta1
kind: KnativeServing
metadata:
  name: knative-serving
  namespace: knative-serving
spec:
  ingress:
    kourier:
      enabled: true
      service-type: ClusterIP
  config:
    network:
      ingress-class: kourier.ingress.networking.knative.dev
    autoscaler:
      enable-scale-to-zero: "false"
EOF

echo "=== Waiting for Knative Serving to become ready ==="
kubectl wait --for=condition=Ready knativeserving/knative-serving \
  -n knative-serving \
  --timeout=300s

echo "=== Knative Serving installed successfully ==="
kubectl get pods -n knative-serving
kubectl get pods -n kourier-system
```