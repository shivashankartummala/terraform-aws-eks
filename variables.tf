variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS control plane."
  type        = string
}

variable "cluster_endpoint_public_access" {
  description = "Whether the EKS API endpoint is reachable publicly."
  type        = bool
  default     = false
}

variable "cluster_addons" {
  description = "Cluster add-ons to enable."
  type        = any
  default = {
    coredns    = {}
    kube-proxy = {}
    vpc-cni    = {}
  }
}

variable "vpc_id" {
  description = "VPC ID used by the EKS cluster."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the EKS cluster and managed node groups."
  type        = list(string)
}

variable "eks_managed_node_group_defaults" {
  description = "Default configuration applied to all managed node groups."
  type        = any
  default = {
    ami_type       = "AL2_x86_64"
    capacity_type  = "ON_DEMAND"
    disk_size      = 50
    instance_types = ["t3.micro"]
  }
}

variable "eks_managed_node_groups" {
  description = "Managed node group definitions."
  type        = any
}

variable "irsa_namespace" {
  description = "Namespace of the Kubernetes service account."
  type        = string
}

variable "irsa_service_account_name" {
  description = "Name of the Kubernetes service account that will assume the IRSA role."
  type        = string
}

variable "irsa_policy_json" {
  description = "IAM policy document in JSON attached to the IRSA role."
  type        = string
}

variable "irsa_policy_name" {
  description = "Optional name for the IAM policy attached to the IRSA role."
  type        = string
  default     = null
}

variable "irsa_role_name" {
  description = "Optional name for the IRSA IAM role."
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags applied to all resources."
  type        = map(string)
  default     = {}
}
