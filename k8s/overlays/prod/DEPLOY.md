# Production deploy runbook

This file documents the recommended, safe deploy order for production.

Follow these steps to deploy changes to production in a way that avoids race conditions between Terraform-created load balancer backends (NEGs) and Kubernetes-created NEGs.

Prerequisites
- You have access to the GCP project and Cloud Build service accounts used by CI.
- `gcloud` and `kubectl` are installed and authenticated with an account that has the required permissions.

High-level sequence (two-phase for NEGs)

1) Ensure shared infra is present (Terraform - Prod)

   cd Terraform/envs/prod
   terraform init
   terraform plan
   terraform apply

   This creates the shared networking, global IP, URL map and certificate(s). Deploying prod first ensures the Load Balancer and Certificate Manager are provisioned.

2) Build and push images

   Use the per-service build pipeline (`ci-templates/service-cloudbuild.yaml`) or your standard build pipeline to build images and update `kustomization.yaml` in the k8s-config repo with the new tags.

   The typical flow is:
   - Build image and push to Artifact Registry
   - Update `services/<service>/kustomization.yaml` newTag to the image tag
   - Push the change to the k8s-config repo

   IMPORTANT: Only push image-tag updates to protected branches or branches that have an approval workflow.

3) Deploy to GKE (apply kustomize)

   Prefer a manual-approved Cloud Build trigger which runs `cloudbuild-prod-apply.yaml` (this file is included in the repo). If you run manually:

   gcloud container clusters get-credentials DEMOAPP-prod --region=us-central1
   kubectl apply -k k8s-config-kustomize/environments/prod

   Wait for rollouts (example):

   NS="DEMOAPP"
   for SVC in agents-api mcp-server partner-portal playwright-crawler n8n; do
     DEPLOY=$(kubectl get deploy -n "${NS}" -l "app.kubernetes.io/name=${SVC}" -o jsonpath='{.items[0].metadata.name}')
     kubectl rollout status "deploy/${DEPLOY}" -n "${NS}" --timeout=10m
   done

4) Attach NEGs to the Load Balancer (Terraform follow-up)

   If your Terraform module attaches GKE NEGs as backend endpoints, run a follow-up Terraform apply to pick up newly created NEGs:

   cd Terraform/envs/prod
   terraform plan
   terraform apply

   Notes:
   - Some workflows create backend services in Terraform that reference NEGs by name. Those NEGs may not exist until after the K8s Service is created and the GKE controller created the NEG. Running Terraform a second time ensures the backend service is updated with existing NEGs.
   - Alternatively, consider implementing a Terraform step that is resilient to missing NEGs (create backend services without attached endpoints, then attach once NEGs exist).

5) Smoke tests

   - Curl the public endpoints (HTTPS) and confirm health endpoints return 200s.

Permissions and safety
- Use Workload Identity for GKE workloads instead of service account keys.
- Store Git credentials / PATs in Secret Manager and grant access only to the Cloud Build SA.
- Protect branches in the k8s-config repo and require PR reviews for production tag updates.

Recovery
- Ensure `demoapp-bucket` has object versioning enabled for Terraform state so you can recover from accidental corruption.

Contact
- If unsure, follow the runbook above and request an operator with Terraform + GCP permissions to assist.

