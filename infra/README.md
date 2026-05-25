# Infrastructure

This directory contains the **environment-level orchestration** of infrastructure via Terragrunt.
The reusable Terraform modules live in `../terraform/` (see that path's CODEOWNERS rule).

## Layout

```
infra/
├── terragrunt.hcl          # root config (backend + provider)
├── envs/
│   ├── prod/{vpc,eks}/     # production stacks
│   └── staging/{vpc}/      # staging stacks
└── modules/                # local module wrappers (if any)
```

## Deploy

```bash
cd infra/envs/prod/eks
terragrunt apply
```
