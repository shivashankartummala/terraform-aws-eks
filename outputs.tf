output "cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS API server endpoint."
  value       = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data for the EKS cluster."
  value       = module.eks.cluster_certificate_authority_data
}

output "oidc_provider_arn" {
  description = "OIDC provider ARN created for IRSA."
  value       = module.eks.oidc_provider_arn
}

output "irsa_role_arn" {
  description = "IAM role ARN intended for the Kubernetes service account."
  value       = aws_iam_role.irsa.arn
}

output "irsa_policy_arn" {
  description = "IAM policy ARN attached to the IRSA role."
  value       = aws_iam_policy.irsa.arn
}

output "service_account_manifest" {
  description = "Rendered Kubernetes ServiceAccount manifest annotated for IRSA."
  value       = local.service_account_manifest
}
