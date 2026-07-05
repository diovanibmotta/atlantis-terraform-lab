provider "aws" {
  region = "us-east-1"
}

provider "github" {
  token = var.github_token
  owner = var.github_owner
}

data "aws_availability_zones" "available" {}

data "aws_route53_zone" "this" {
  name         = "fluxup.com.br"
  private_zone = false
}

locals {
  name     = "atlantis"
  vpc_cidr = "10.20.0.0/16"
  azs      = slice(data.aws_availability_zones.available.names, 0, 3)

  tags = {
    Project     = "atlantis-lab"
    Environment = "lab"
    ManagedBy   = "terraform"
  }
}

resource "random_password" "webhook_secret" {
  length  = 32
  special = false
}

module "secrets_manager" {
  source  = "terraform-aws-modules/secrets-manager/aws"
  version = "~> 2.0"

  for_each = {
    github-token = {
      secret_string = var.github_token
    }
    github-webhook-secret = {
      secret_string = random_password.webhook_secret.result
    }
  }

  name_prefix             = each.key
  recovery_window_in_days = 0
  secret_string           = each.value.secret_string

  tags = local.tags
}

module "atlantis" {
  source  = "terraform-aws-modules/atlantis/aws"
  version = "5.1.0"

  name   = local.name
  vpc_id = module.vpc.vpc_id

  # ECS Container Definition
  atlantis = {
    environment = [
      {
        name  = "ATLANTIS_GH_USER"
        value = var.github_user
      },
      {
        name  = "ATLANTIS_REPO_ALLOWLIST"
        value = join(",", var.repo_allowlist)
      },
      {
        name  = "ATLANTIS_HIDE_PREV_PLAN_COMMENTS"
        value = "true"
      },
    ]
    secrets = [
      {
        name      = "ATLANTIS_GH_TOKEN"
        valueFrom = module.secrets_manager["github-token"].secret_arn
      },
      {
        name      = "ATLANTIS_GH_WEBHOOK_SECRET"
        valueFrom = module.secrets_manager["github-webhook-secret"].secret_arn
      },
    ]
  }

  # ECS Service
  service = {
    subnet_ids = module.vpc.private_subnets

    task_exec_secret_arns = [for sec in module.secrets_manager : sec.secret_arn]
    tasks_iam_role_policies = {
      AdministratorAccess = "arn:aws:iam::aws:policy/AdministratorAccess"
    }
  }

  # ALB
  alb = {
    subnet_ids                 = module.vpc.public_subnets
    enable_deletion_protection = false
  }

  # Route53 + ACM
  route53_zone_id     = data.aws_route53_zone.this.zone_id
  route53_record_name = "atlantis"

  tags = local.tags
}

module "github_repository_webhooks" {
  source  = "terraform-aws-modules/atlantis/aws//modules/github-repository-webhook"
  version = "5.1.0"

  repositories = ["atlantis-terraform-lab"]

  webhook_url    = "${module.atlantis.url}/events"
  webhook_secret = random_password.webhook_secret.result
}

module "sqs_test_queue" {
  source  = "terraform-aws-modules/sqs/aws"
  version = "~> 4.0"

  name = "${local.name}-test-queue"

  tags = local.tags
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = local.name
  cidr = local.vpc_cidr

  azs             = local.azs
  private_subnets = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 4, k)]
  public_subnets  = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 8, k + 48)]

  enable_nat_gateway = true
  single_nat_gateway = true

  tags = local.tags
}
