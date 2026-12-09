# Azure Terraform roots

Azure infrastructure is split into independent Terraform roots so that state,
permissions, change frequency, and teardown order remain explicit.

| Root | State key | Purpose |
| --- | --- | --- |
| `bootstrap` | `stryderazure/bootstrap.tfstate` | State storage, budget and GitHub OIDC prerequisites |
| `foundation` | `stryderazure/foundation.tfstate` | Resource groups, networking, ACR and AKS |
| `edge` | `stryderazure/edge.tfstate` | Azure DNS, Private Link Service and Front Door |

No deployable Terraform is included in Phase 0. Each root currently contains a
README that defines its future ownership and dependencies.

## Fixed lab inputs

- Subscription: `enterprise-recruit`
- Subscription ID: `bb60c43f-ca96-49b6-8a00-908edcd17a4a`
- Location: `uksouth`
- Naming prefix: `stryder-azure`
- State prefix: `stryderazure`
- Monthly budget amount: `45` in the subscription billing currency

Never commit Azure credentials, database passwords, Vault bootstrap material,
Terraform state, saved plans, or generated kubeconfig files.
