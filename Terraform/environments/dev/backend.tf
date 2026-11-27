terraform {
  backend "gcs" {
    bucket = "demoapp-bucket"
    prefix = "terraform/state/dev"
  }
}





