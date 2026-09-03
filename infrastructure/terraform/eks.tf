resource "aws_eks_cluster" "devsecops" {
  name     = "devsecops-eks-cluster"
  role_arn = aws_iam_role.eks_cluster_role.arn
  version  = "1.33"

  vpc_config {
    subnet_ids = [
      aws_subnet.public_a.id,
      aws_subnet.public_b.id
    ]
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]

  tags = {
    Name      = "devsecops-eks-cluster"
    ManagedBy = "Terraform"
  }
}

resource "aws_eks_node_group" "devsecops" {
  cluster_name    = aws_eks_cluster.devsecops.name
  node_group_name = "devsecops-node-group"
  node_role_arn   = aws_iam_role.eks_node_role.arn

  subnet_ids = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]

  instance_types = ["t3.medium"]

  scaling_config {
    desired_size = 1
    min_size     = 1
    max_size     = 1
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.eks_ecr_read_policy
  ]

  tags = {
    Name      = "devsecops-eks-node"
    ManagedBy = "Terraform"
  }
}