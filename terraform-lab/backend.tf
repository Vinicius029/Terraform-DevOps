terraform {
  backend "s3" {
    bucket  = "terraformstateslab"
    key     = "app/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}
