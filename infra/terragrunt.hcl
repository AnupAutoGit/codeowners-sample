# Root Terragrunt config — shared backend and provider for all stacks
remote_state {
  backend = "s3"
  config = {
    bucket         = "anup-org-tfstate"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "anup-org-tfstate-lock"
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOT
provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = {
      ManagedBy = "terragrunt"
      Repo      = "codeowners-sample"
    }
  }
}
EOT
}
