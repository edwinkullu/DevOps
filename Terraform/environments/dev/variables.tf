variable "project_id" {
  description = "The GCP project ID"
  type        = string
}


variable "region" {
  description = "The GCP region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "name" {
  description = "The prefix to use for all resource names"
  type        = string
  default     = "DEMOAPP"
}

# GKE Specific Variables
variable "master_ipv4_cidr_block" {
  type    = string
  default = "10.101.0.0/28"
}

variable "node_count" {
  type    = number
  default = 1
}

variable "machine_type" {
  type    = string
  default = "e2-medium"
}
