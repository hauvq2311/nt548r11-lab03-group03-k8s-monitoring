# Local state is used by default for AWS Academy labs (ignored via infra/.gitignore).
# Uncomment and pass -backend-config="bucket=<bucket>" if using S3 remote state.
#
# terraform {
#   backend "s3" {
#     key          = "environments/lab/terraform.tfstate"
#     region       = "us-east-1"
#     encrypt      = true
#     use_lockfile = true
#   }
# }
