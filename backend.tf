terraform {
  backend "s3" {
    bucket         = "gnanaprakasam-terraform-state-2026"
    key            = "terraform-aws-project/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}