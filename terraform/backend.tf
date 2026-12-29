terraform {
  backend "s3" {
    bucket       = "employee-management-terraform-state"
    key          = "eks/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}