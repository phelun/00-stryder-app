terraform {
  backend "s3" {
    bucket       = "vpc-states"
    key          = "00-stryder-app/app-bucket/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
