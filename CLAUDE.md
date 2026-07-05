# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

Lab for testing Terraform automation with Atlantis — plan/apply triggered via Pull Request comments.

## Atlantis Workflow

Atlantis listens to GitHub PR comments and runs Terraform commands on the server side:
- `atlantis plan` — triggers `terraform plan` and posts output as PR comment
- `atlantis apply` — triggers `terraform apply` after plan is approved
- `atlantis unlock` — releases lock on a workspace

Plans require approval before apply (configurable in `atlantis.yaml`).

## Key Files

- `atlantis.yaml` — defines projects, workflows, and autoplan config (create this at repo root)
- `*.tf` — Terraform configuration files
- `.terraform.lock.hcl` — provider lock file (commit this)

## Terraform Commands (local)

```bash
terraform init         # initialize providers
terraform validate     # validate config
terraform plan         # preview changes
terraform apply        # apply changes
terraform fmt -check   # check formatting
terraform fmt -recursive  # fix formatting
```

## Atlantis Config (`atlantis.yaml`)

When adding new Terraform projects, define them in `atlantis.yaml`:

```yaml
version: 3
projects:
  - name: my-project
    dir: path/to/module
    workspace: default
    autoplan:
      when_modified: ["*.tf", "**/*.tf"]
      enabled: true
```

## State & Variables

- State backends configured per project (typically S3 + DynamoDB for locking)
- `.tfvars` files are gitignored — pass via `-var-file` or Atlantis `var_files` config
- Secrets go through environment variables or a secrets manager, never in `.tf` files
