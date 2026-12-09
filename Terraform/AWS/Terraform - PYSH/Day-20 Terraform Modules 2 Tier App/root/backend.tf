# S3 for Backend
terraform {
  backend "s3" {
    bucket       = "terraform-bucketttttt"
    key          = "Terraform-State"
    region       = "us-east-1"
    use_lockfile = true
  }
}


# If you wish to use Dynamo DB for locking Go and Create a Dynamo DB table and use the Partition key as LockID only then it can be used and add the below code in the backend.tf file
