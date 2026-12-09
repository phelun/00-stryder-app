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

Pull requests validate formatting and create a Terraform plan using a dedicated
read-only OIDC role. After merge, commits reaching `main` automatically apply
the reviewed configuration using the deployment role.

The workflow operates only on `infra/app-bucket`. Bootstrap is managed and
applied locally and does not trigger the application infrastructure pipeline.

GitHub exchanges its short-lived OIDC token for the
`stryder-github-actions-terraform` role. No long-lived AWS access keys are
stored in GitHub.

After applying bootstrap locally, merge the configuration into `main`. GitHub
Actions will plan and apply the application bucket automatically.

The bucket is encrypted, versioned, blocks public access, and is protected from
accidental Terraform destruction.
