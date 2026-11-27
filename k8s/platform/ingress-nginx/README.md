# Ingress-NGINX for GKE (N-Apps Architecture)

This directory manages the core "Internal Firewall" and routing layer for the N-Apps architecture.

## How it works with GCP

Instead of the standard `LoadBalancer` service type (which spins up an L4 External TCP Load Balancer), we integrate Ingress-NGINX directly with our **Global HTTPS Load Balancer (L7)** built in Terraform Phase 1. 

We do this using **Network Endpoint Groups (NEGs)**.

### Deployment Instructions

To install the NGINX Ingress Controller configured for GCP Global LB integration, apply the standard Helm chart with the GCP NEG annotations:

```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update

# Install the ingress controller, annotating its Service to create a GCP NEG
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace \
  --set controller.service.type=ClusterIP \
  --set controller.service.annotations."cloud\.google\.com/neg"='{"ingress": true}' \
  --set controller.metrics.enabled=true \
  --set controller.podSecurityContext.runAsNonRoot=true
```

## Connecting back to Terraform

Once the Helm chart is deployed, GKE will automatically create a Network Endpoint Group (NEG) for the `ingress-nginx-controller` Service. 

You must take the name of that auto-generated NEG and attach it to the Backend Service of the Global HTTPS Load Balancer in Terraform (`modules/lb/main.tf`).

## Exposing Applications

Individual applications (like `portal` or `api`) will use standard Kubernetes `Ingress` resources:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: portal-ingress
  namespace: portal
  annotations:
    kubernetes.io/ingress.class: nginx
spec:
  rules:
  - host: app.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: portal-service
            port:
              number: 8080
```
