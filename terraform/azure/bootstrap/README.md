# Azure bootstrap

This root creates the Azure resources required before the remaining Terraform
roots can use GitHub OIDC and remote state.

## Resources

- State and lab resource groups.
- A private Azure Blob container with versioning and 30-day soft deletion.
- Separate user-assigned managed identities for pull-request plans and protected
  environment applies.
- Federated credentials use GitHub's immutable owner/repository ID subject
  format rather than rename-sensitive repository names.
- The plan identity has subscription Reader and state Blob Reader only.
- The apply identity has subscription Reader, Contributor on only the lab
  resource group, and state Blob Contributor.
- The human bootstrap operator's Entra object ID is explicit, so CI cannot
  replace that role assignment with whichever identity happens to run Terraform.
- Storage Blob Data Contributor on the state account for the human bootstrap
  operator, preserving break-glass state access without storage keys.
- A monthly subscription budget with actual and forecast alerts to subscription
  Owners.

Azure Blob leases provide Terraform state locking automatically. Storage access
keys are disabled; the backend uses Microsoft Entra ID authentication.

## First deployment

The backend does not exist yet, so perform the first apply locally while logged
in with Azure CLI:

```shell
az account set --subscription bb60c43f-ca96-49b6-8a00-908edcd17a4a
terraform init -backend=false
terraform plan -out=bootstrap.tfplan
terraform apply bootstrap.tfplan
```

Review all output before applying. This creates Azure resources and may incur
small storage charges.

## Migrate local state to Azure

Capture the generated names and migrate the state:

```shell
export TF_STATE_ACCOUNT="$(terraform output -raw state_storage_account_name)"

cp backend.tf.example backend.tf
terraform init -migrate-state -force-copy \
  -backend-config="resource_group_name=rg-stryder-azure-tfstate-uksouth" \
  -backend-config="storage_account_name=${TF_STATE_ACCOUNT}" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=stryderazure/bootstrap.tfstate" \
  -backend-config="use_azuread_auth=true"
```

After confirming the remote state exists, configure the repository variables
printed by `terraform output github_repository_variables`. Do not commit the
local state file. Keep a secure backup until migration is verified.

## GitHub protection

Create a GitHub environment named `azure-lab`, restrict deployment to `main`,
and add a required reviewer. The apply workflow uses this environment, so its
approval is the human gate and its OIDC subject matches the environment
federated credential.

Destroy this root last.
