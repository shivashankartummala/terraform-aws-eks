terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

locals {
  common_tags = merge(
    {
      ManagedBy = "Terraform"
      Module    = "terraform-aws-eks"
    },
    var.tags
  )

  oidc_provider_subject  = "${replace(module.eks.cluster_oidc_issuer_url, "https://", "")}:sub"
  oidc_provider_audience = "${replace(module.eks.cluster_oidc_issuer_url, "https://", "")}:aud"

  service_account_manifest = yamlencode({
    apiVersion = "v1"
    kind       = "ServiceAccount"
    metadata = {
      name      = var.irsa_service_account_name
      namespace = var.irsa_namespace
      annotations = {
        "eks.amazonaws.com/role-arn" = aws_iam_role.irsa.arn
      }
    }
  })
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.37.1"

  cluster_name                    = var.cluster_name
  cluster_version                 = var.cluster_version
  cluster_endpoint_public_access  = var.cluster_endpoint_public_access
  cluster_endpoint_private_access = true

  vpc_id     = var.vpc_id
  subnet_ids = var.private_subnet_ids

  enable_irsa = true

  cluster_addons = var.cluster_addons

  eks_managed_node_group_defaults = var.eks_managed_node_group_defaults
  eks_managed_node_groups         = var.eks_managed_node_groups

  tags = merge(
    local.common_tags,
    {
      Name = var.cluster_name
    }
  )
}

data "aws_iam_policy_document" "irsa_assume_role" {
  statement {
    sid     = "AllowAssumeRoleForServiceAccount"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [module.eks.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = local.oidc_provider_subject
      values   = ["system:serviceaccount:${var.irsa_namespace}:${var.irsa_service_account_name}"]
    }

    condition {
      test     = "StringEquals"
      variable = local.oidc_provider_audience
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "irsa" {
  name        = coalesce(var.irsa_policy_name, "${var.cluster_name}-${var.irsa_service_account_name}-policy")
  description = "Least-privilege policy for ${var.irsa_namespace}/${var.irsa_service_account_name}."
  policy      = var.irsa_policy_json

  tags = local.common_tags
}

resource "aws_iam_role" "irsa" {
  name               = coalesce(var.irsa_role_name, "${var.cluster_name}-${var.irsa_service_account_name}-irsa")
  assume_role_policy = data.aws_iam_policy_document.irsa_assume_role.json

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "irsa" {
  role       = aws_iam_role.irsa.name
  policy_arn = aws_iam_policy.irsa.arn
}
