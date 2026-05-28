terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

resource "aws_eks_cluster" "main" {
  name     = "${var.project}-${var.env}-eks"
  role_arn = aws_iam_role.cluster.arn
  version  = var.k8s_version

  vpc_config {
    subnet_ids              = var.private_subnet_ids
    endpoint_private_access = true
    endpoint_public_access  = var.env != "prod"
  }

  enabled_cluster_log_types = ["api", "audit", "authenticator"]
  tags = var.tags
  depends_on = [aws_iam_role_policy_attachment.cluster_policy]
}

resource "aws_eks_node_group" "apps" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.project}-${var.env}-apps"
  node_role_arn   = aws_iam_role.nodes.arn
  subnet_ids      = var.private_subnet_ids
  instance_types  = var.instance_types
  capacity_type   = var.env == "prod" ? "ON_DEMAND" : "SPOT"

  scaling_config {
    desired_size = var.desired_nodes
    min_size     = var.min_nodes
    max_size     = var.max_nodes
  }
  tags = var.tags
}

resource "aws_iam_role" "cluster" {
  name = "${var.project}-${var.env}-eks-cluster"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "eks.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy_attachment" "cluster_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.cluster.name
}

resource "aws_iam_role" "nodes" {
  name = "${var.project}-${var.env}-eks-nodes"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

variable "project"            { type = string }
variable "env"                { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "k8s_version"        { type = string; default = "1.29" }
variable "instance_types"     { type = list(string); default = ["t3.medium"] }
variable "desired_nodes"      { type = number; default = 2 }
variable "min_nodes"          { type = number; default = 1 }
variable "max_nodes"          { type = number; default = 10 }
variable "tags"               { type = map(string); default = {} }

output "cluster_name"     { value = aws_eks_cluster.main.name }
output "cluster_endpoint" { value = aws_eks_cluster.main.endpoint }
