output "ecr_repository_url" {
  description = "ECR repository URL for the Board Game application"
  value       = aws_ecr_repository.hackathon_app.repository_url
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.devsecops.name
}

output "eks_cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = aws_eks_cluster.devsecops.endpoint
}

output "ec2_public_ip" {
  description = "DevSecOps runner public IP"
  value       = aws_instance.devsecops_runner.public_ip
}