output "lb_ip" {
  value       = google_compute_global_address.ip.address
  description = "External IP of the HTTPS load balancer"
}

output "url_map_id" {
  value       = google_compute_url_map.map.id
  description = "ID of the URL map (used by GKE Ingress to attach NEG backends)"
}

# output "security_policy_name" {
#   value       = google_compute_security_policy.policy.name
#   description = "Name of the Cloud Armor security policy to attach to GKE BackendConfigs"
# }
