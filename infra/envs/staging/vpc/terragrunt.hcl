include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules//vpc"
}

inputs = {
  environment = "staging"
  cidr_block  = "10.1.0.0/16"
  azs         = ["us-east-1a", "us-east-1b"]
  enable_nat  = true
  single_nat  = true
}
