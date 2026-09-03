resource "aws_ecr_repository" "hackathon_app" {
  name                 = "hackathon-app"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name        = "hackathon-app"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}