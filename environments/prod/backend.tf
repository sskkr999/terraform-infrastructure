terraform {
  backend "s3" {
    bucket       = "sskkr-terraform-state-20261221"
    key          = "prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}