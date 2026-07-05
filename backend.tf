terraform {
  backend "s3" {
    bucket       = "atlantis-terraform-lab-trfstate"
    key          = "atlantis-lab/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
