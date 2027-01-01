variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "name" {
  type    = string
  default = "lab-tf"
}

variable "tags" {
  type = map(string)
  default = {
    Project     = "guestbook-monitoring"
    Lab         = "lab03"
    Environment = "lab"
    ManagedBy   = "Terraform"
  }
}

# EKS cluster configuration (Lab 3)
variable "eks_cluster_name" {
  type    = string
  default = "lab-eks-cluster"
}

variable "eks_cluster_version" {
  type    = string
  default = "1.35"
}

variable "eks_node_instance_types" {
  type    = list(string)
  default = ["t3.large"]
}

variable "eks_vpc_cidr" {
  type    = string
  default = "10.40.0.0/16"
}

variable "eks_availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}

variable "eks_public_subnet_cidrs" {
  type    = list(string)
  default = ["10.40.1.0/24", "10.40.2.0/24"]
}

variable "eks_private_subnet_cidrs" {
  type    = list(string)
  default = ["10.40.11.0/24", "10.40.12.0/24"]
}

variable "eks_tags" {
  description = "Extra tags for EKS resources, merged over var.tags"
  type        = map(string)
  default = {
    Task = "lab3-monitoring"
  }
}
