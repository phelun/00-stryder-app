# Infrastructure

This directory contains the Terraform bootstrap root module:

- `bootstrap`: creates the GitHub Actions IAM role.
- `app-bucket`: creates the application S3 bucket through GitHub Actions.

## Prerequisites

- Terraform 1.10 or newer
- AWS credentials for account `658951324167`
- Permission to manage S3 and IAM resources in `eu-west-1`

## Bootstrap

The existing `vpc-states` bucket stores bootstrap state under the
`00-stryder-app/` prefix but is not managed by this configuration. Bootstrap
creates only the GitHub Actions role and its scoped permissions:

```shell
terraform -chdir=infra/bootstrap init
terraform -chdir=infra/bootstrap plan -out=bootstrap.tfplan
terraform -chdir=infra/bootstrap apply bootstrap.tfplan
```

## GitHub Actions

Pull requests validate formatting and the bootstrap configuration without
receiving AWS credentials. After bootstrap has created the role, run the
`Terraform` workflow manually from `main` to verify OIDC federation.

GitHub exchanges its short-lived OIDC token for the
`stryder-github-actions-terraform` role. No long-lived AWS access keys are
stored in GitHub.

After applying bootstrap locally and merging the configuration into `main`, run
the `Terraform` workflow manually:

1. Select `plan` to review the proposed application bucket.
2. Select `apply` to create it from the reviewed configuration.

The bucket is encrypted, versioned, blocks public access, and is protected from
accidental Terraform destruction.
