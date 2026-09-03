resource "aws_instance" "devsecops_runner" {
  ami           = "ami-0a14f53a6fe4dfcd1"
  instance_type = "t3.medium"
  key_name      = "Balu"

  subnet_id = aws_subnet.public_a.id

  vpc_security_group_ids = [
    aws_security_group.devsecops_sg.id
  ]

  iam_instance_profile = aws_iam_instance_profile.devsecops_runner.name

  tags = {
    Name        = "DevSecOps-Runner"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }

  user_data = file("${path.module}/install.sh")
}