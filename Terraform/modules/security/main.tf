# Fetch project metadata — use .number to avoid hardcoding it as a variable
data "google_project" "current" {
  project_id = var.project_id
}

# --- WORKLOAD IDENTITY: GCP Service Account (GSA) ---
resource "google_service_account" "gke_sa" {
  account_id   = "${lower(var.name)}-${var.environment}-gke-sa"
  display_name = "GKE Service Account for ${var.name} (${var.environment})"
}

# IAM: Bind GSA to each app's Kubernetes Service Account (KSA)
resource "google_service_account_iam_member" "workload_identity_user" {
  for_each           = toset(["app1-ksa", "app2-ksa"])
  service_account_id = google_service_account.gke_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[apps-${var.environment}/${each.key}]"

  # Explicit dependency to ensure the cluster's Identity Pool is fully registered before IAM binding
  depends_on = [var.gke_cluster_id]
}

# IAM: Allow GSA to read secrets
resource "google_project_iam_member" "secret_accessor" {
  project = var.project_id
  role    = "roles/secretmanager.secretAccessor"
  member  = "serviceAccount:${google_service_account.gke_sa.email}"
}
