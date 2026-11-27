# "N Apps" Platform Architecture

This document outlines the modernized, scalable architecture for deploying an arbitrary number of applications ("N Apps") securely on Google Cloud Platform. 

Our architecture is understood via three distinct perspectives:
1. **Global Traffic & Edge Security (The "Front Door")**
2. **GKE Internal Architecture (The "Wiring")**
3. **Secure DevOps Management Layer (Deployment & Secrets)**

---

## 1. Global Traffic & Edge Security (The "Front Door")

This perspective shows how internet users reach the platform and how fixed GCP infrastructure components protect the flexible application namespaces inside GKE.

### Infrastructure Components
- **Global HTTPS Load Balancer**: A single global anycast IP address that handles TLS termination.
- **WAF (Cloud Armor)**: Protects against OWASP Top 10 vulnerabilities, DDoS attacks, and enforces rate-limiting.
- **Cloud NAT**: Allows GKE nodes (which have no public IPs) to securely pull images and talk to external APIs.

```mermaid
graph TD
    classDef explicit fill:#1e1e1e,stroke:#fff,color:#fff;
    classDef edge fill:#04b,stroke:#fff,color:#fff;
    classDef secure fill:#064,stroke:#fff,color:#fff;

    Users[Internet Users] -->|HTTPS 443| LB
    
    subgraph GCP Edge
    WAF[Cloud Armor WAF] -.->|Protects| LB(Global HTTPS LB)
    Cert[Certificate Manager] -.->|TLS Term| LB
    end
    
    subgraph VPC [VPC: 10.0.0.0/16]
        subgraph Subnet [Private Subnet: 10.0.0.0/24]
            LB -->|Decrypted Traffic| Ingress[Ingress-NGINX Controller]
            NAT[Cloud NAT / Router] -.->|Secure Egress| Internet[External APIs]
        end
    end
    
    class LB edge;
    class Users,WAF,Cert,NAT,Internet explicit;
    class Ingress secure;
```

---

## 2. GKE Internal Architecture (The "Wiring")

This view zooms in on the GKE Standard cluster. It explains the "internal firewall" that allows multiple applications to be safely hosted on the same infrastructure using strict isolation.

### The Single "apps-prod" Namespace
We deploy all N-Apps into a single, centralized Kubernetes namespace called **`apps-prod`**. 
To maintain extreme security within a shared namespace, we utilize **Dataplane V2** to enforce strict eBPF Network Policies:
- **Default Deny-All**: A blanket policy applied to `apps-prod`. Even though `app1` and `app2` are in the same namespace, they **cannot** talk to each other without an explicit allow rule.
- **Ingress Allow**: The only allowed traffic is from the explicitly whitelisted Ingress Controller.

### 💡 CoreDNS Hairpin Optimization (Internal Proxies)
When an internal Pod requests a public domain (e.g., `app2.example.com`), we employ a custom CoreDNS `kube-dns` configuration (`k8s/platform/dns/coredns-custom.yaml`). 
Instead of the traffic looping out to the public Global Load Balancer, traversing the internet, and coming back in (causing egress fees), CoreDNS secretly intercepts the query and rewrites the address to the internal `ingress-nginx-controller`. This gives developers the convenience of using public URLs while keeping the traffic perfectly localized and cost-free inside the VPC.


```mermaid
graph LR
    classDef secure fill:#064,stroke:#fff,color:#fff;
    classDef block fill:#800,stroke:#fff,color:#fff;
    classDef ns fill:#223,stroke:#668,stroke-dasharray: 5 5;

    Ingress[Ingress Controller]
    
    subgraph "Namespace: apps-prod"
        App1[App1 Pods]
        App2[App2 Pods]
        AppN[AppN Pods]
    end
    
    Ingress -->|✅ Allowed| App1
    Ingress -->|✅ Allowed| App2
    Ingress -->|✅ Allowed| AppN
    
    App1 -...->|❌ Blocked| App2
    App2 -...->|❌ Blocked| AppN

    class App1,App2,AppN,Ingress secure;
    class block block;
```

---

## 3. Secure DevOps Management Layer

This layer dictates how code leaves GitHub, retrieves highly sensitive secrets, and securely lands in the target application's isolated namespace.

> **Conceptual Overview:**
> ![GKE CI/CD Conceptual Flow](./images/gke_cicd_architecture.png)

### The Ecosystem

- **Unified Pipeline (`cloudbuild-n-apps.yaml`)**: An identical CI/CD pipeline triggered by a variable `_APP_NAME`, preventing fragmented `cloudbuild.yaml` logic scattered across repositories.
- **Kustomize Skeletons (`k8s/apps/`)**: Generic folders that act as deployment blueprints for any new app.
- **CSI Secret Manager**: K8s Secrets are banned. We use native GCP Workload Identity (KSA -> GSA) and the CSI driver to mount secrets natively into Pods at runtime.

```mermaid
sequenceDiagram
    participant Dev as Developer / Git
    participant CB as Cloud Build
    participant K8s as GKE (Kustomize)
    participant SM as GCP Secret Manager

    Dev->>CB: Trigger build (passes _APP_NAME=app1)
    CB->>K8s: kustomize edit set image ...
    CB->>K8s: kubectl apply -k k8s/apps/app1
    
    Note over K8s,SM: Pod Startup Phase
    K8s->>SM: Auth via Workload Identity (GSA)
    SM-->>K8s: Stream secrets via CSI Driver
    Note right of K8s: App starts with secrets mounted at /mnt/secrets
```

---

## 🚀 Deployment Guide: Deploying a New Service

To launch a new service (e.g., `app3`), you do **not** need to write Terraform, PowerShell, or complex YAMLs.

1. **Clone the Blueprint**
   ```bash
   # Duplicate an existing app skeleton
   cp -r k8s/apps/app1 k8s/apps/app3
   ```

2. **Customize the Skeleton**
   Open the files in `k8s/apps/app3/` and perform a find/replace:
   - `kustomization.yaml`: Change namespace to `namespace: app3`.
   - `ingress.yaml`: Change host to `host: app3.yourdomain.com`.
   - `secret-provider.yaml`: Target the specific GCP secrets needed by this app.

3. **Deploy via Cloud Build**
   Run the unified pipeline, passing your new app's name:
   ```bash
   gcloud builds submit --config cloudbuild-n-apps.yaml \
     --substitutions=_APP_NAME=app3
   ```
   *Note: In production, this is triggered automatically via GitHub Triggers.*
