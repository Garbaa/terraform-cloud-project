terraform {
  backend "s3" {
    bucket       = "cloud5-tfstate-haythem-1234"
    key          = "test/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}