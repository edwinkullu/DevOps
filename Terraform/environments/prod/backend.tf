terraform {
  backend "gcs" {
    bucket = "demoapp-bucket"
    prefix = "terraform/state/prod"  # Separate state for prod environment
  }
}





