terraform {
  backend "s3" {
    # Replace with your actual S3 bucket name created for Terraform state
    # Run: aws s3 mb s3://your-bucket-name --region ap-south-1
    bucket = "your-terraform-state-bucket"
    key    = "jenkins-server/terraform.tfstate"
    region = "ap-south-1"
  }
}
