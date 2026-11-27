# 🚀 DEMOAPP DevOps

Welcome to the DEMOAPP DevOps repository. This project manages the infrastructure, deployment pipelines, and environment configurations for the DEMOAPP platform on Google Cloud Platform (GCP).

---

## 🏗️ Infrastructure Architecture

The platform is built on a modern, scalable architecture leveraging Google Cloud's best-of-breed services. We are currently migrating from a hybrid Cloud Run/MIG setup to a unified **Google Kubernetes Engine (GKE)** environment.

### High-Level Architecture
```mermaid
graph TD
    User((User)) -->|HTTPS/SSL| GLB[Global Load Balancer]
    GLB -->|URL Map| CloudRun[Cloud Run (Legacy/Staging)]
    GLB -->|Standalone NEG| GKE[Google Kubernetes Engine (Production)]
    
    subgraph GKE Cluster
        Services[K8s Services] --> PartnerPortal[Partner Portal]
        Services --> AgentsAPI[Agents API]
        Services --> MCPServer[MCP Server]
        Services --> n8n[n8n Automation]
        Services --> Crawler[Playwright Crawler]
        
        Services -.-> NEGs[Standalone NEGs]
    end

    NEGs --- GLB

    subgraph Dependency Layer
        GKE -.-> SM[Secret Manager]
        GKE -.-> AR[Artifact Registry]
        GKE -.-> DB[(Supabase / MongoDB)]
    end

    subgraph CI/CD Pipeline
        GH[GitHub] -->|Push| GCB[Cloud Build]
        GCB -->|Build/Push| AR
        GCB -->|Deploy| GKE
    end
```

### Key Components
- **Orchestration**: Google Kubernetes Engine (Autopilot Cluster).
- **Traffic Management**: Global External HTTP(S) Load Balancer with **Standalone NEGs**.
- **Configuration**: Kustomize for multi-environment manifest management.
- **SSL**: Google-managed wildcard certificates (`*.example.com`).
- **Secrets**: GCP Secret Manager with CSI Secret Store Driver.

---

## 📁 Repository Structure

- **[gke-k8s/](gke-k8s/)**: Main Kubernetes configuration home.
  - `k8s-config-kustomize/`:
    - `common/`: Reusable base manifests and components.
    - `services/`: Core service-specific definitions (Aligned with Live).
    - `environments/`: Overlays for `prod` and `stage`.
- **[Terraform/](Terraform/)**: Infrastructure-as-code (VPC, Global LB, Hybrid Backends).
- **[apps/](apps/)**: Application-specific CI/CD and legacy configuration data.
- **[scripts/](scripts/)**: Utility scripts for secret management and DevOps tasks.

---

## 📖 Essential Documentation

- **[GKE Modernization Roadmap](docs/INFRASTRUCTURE_MODERNIZATION.md)**: Details the migration from Cloud Run to GKE.
- **[Knowledge Transfer Guide](docs/DEMOAPP%20DevOps.md)**: Deep-dive into technical architecture and operations.
- **[Environment Guide](docs/ENV.md)**: Reference for all environment variables and secrets.

---

## 🚀 Quick Start (GKE Deployment)

To deploy the production stack via Kustomize:
```bash
kubectl apply -k gke-k8s/k8s-config-kustomize/environments/prod
```

For secret synchronization:
```powershell
.\scripts\push-gcp-secrets.ps1 -ProjectId "your-project-id"
```

---
*Last Updated: January 2026 | Modernization Status: ✅ GKE Ready*