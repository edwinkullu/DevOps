variable "project_id" {
  type        = string
  description = "GCP project ID"
}


variable "region" {
  type        = string
  description = "GCP region (KMS key rings are regional)"
}

variable "name" {
  type        = string
  description = "Base name prefix for all resources"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "gke_cluster_id" {
  type        = string
  description = "ID of the GKE cluster (used for dependency ordering)"
}
