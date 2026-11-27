variable "project_id" {
  type = string
}

variable "zone" {
  type        = string
  description = "GCP zone for the GKE cluster (zone-scoped = faster upgrades)"
}

variable "name" {
  type        = string
  description = "Base name prefix for GKE resources"
}

variable "cluster_name" {
  type        = string
  description = "Override the GKE cluster name (e.g. CBMO-UAT, CBMO-PROD). Defaults to <name>-gke-cluster."
  default     = ""
}

variable "dns_prefix" {
  type        = string
  description = "DNS prefix used in cluster resource naming (mirrors aks_dns_prefix)"
  default     = ""
}

variable "network" {
  type        = string
  description = "The VPC self-link / ID"
}

variable "subnetwork" {
  type        = string
  description = "The subnet self-link / ID"
}

variable "master_ipv4_cidr_block" {
  type        = string
  description = "IP range for the GKE control plane (must not overlap with node/pod/svc CIDRs)"
  default     = "10.100.0.0/28"
}

# ── Node pool sizing (mirrors AKS initial / min / max) ──────────────────────

variable "initial_node_count" {
  type        = number
  description = "Initial number of nodes per zone at cluster creation"
  default     = 1
}

variable "min_node_count" {
  type        = number
  description = "Minimum nodes for Cluster Autoscaler"
  default     = 1
}

variable "max_node_count" {
  type        = number
  description = "Maximum nodes for Cluster Autoscaler"
  default     = 3
}

variable "machine_type" {
  type        = string
  description = "GCE machine type for node pool VMs"
  default     = "n2-standard-8" # 8 vCPU / 32 GiB — equivalent to Standard_D8as_v5
}

variable "preemptible" {
  type    = bool
  default = false
}


