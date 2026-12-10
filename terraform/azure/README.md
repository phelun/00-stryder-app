# Azure Terraform roots

Azure infrastructure is split into independent Terraform roots so that state,
permissions, change frequency, and teardown order remain explicit.

| Root | State key | Purpose |
| --- | --- | --- |
| `bootstrap` | `stryderazure/bootstrap.tfstate` | State storage, budget and GitHub OIDC prerequisites |
| `networking` | `stryderazure/networking.tfstate` | VNet, subnets, NSGs and related networking |
| `platform` | `stryderazure/platform.tfstate` | Minimal ACR and AKS platform |
| `edge` | `stryderazure/edge.tfstate` | Azure DNS, Private Link Service and Front Door |

The bootstrap root is deployed first. See its README for the one-time local
apply and state-migration procedure.

## Fixed lab inputs

- Subscription: `enterprise-recruit`
- Subscription ID: `bb60c43f-ca96-49b6-8a00-908edcd17a4a`
- Location: `uksouth`
- Naming prefix: `stryder-azure`
- State prefix: `stryderazure`
- Monthly budget amount: `45` in the subscription billing currency

Never commit Azure credentials, database passwords, Vault bootstrap material,
Terraform state, saved plans, or generated kubeconfig files.
