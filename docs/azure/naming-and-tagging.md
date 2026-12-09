# Azure naming and tagging

## Naming

Use lowercase names derived from these components:

`stryder-azure-<environment>-<resource>-<region>-<instance>`

Examples:

- Resource group: `rg-stryder-azure-lab-uksouth`
- Virtual network: `vnet-stryder-azure-lab-uksouth-001`
- AKS cluster: `aks-stryder-azure-lab-uksouth-001`

For resources with restrictive or globally unique names, remove punctuation and
append a deterministic uniqueness suffix. For example, the future state storage
account will start with `stryderazure` and add a suffix rather than assuming the
bare name is globally available.

## Required tags

Every taggable resource must receive:

| Tag | Phase 0 value |
| --- | --- |
| `project` | `stryder-azure` |
| `environment` | `lab` |
| `managed-by` | `terraform` |
| `repository` | `phelun/00-stryder-app` |
| `cost-centre` | `learning` |
| `owner` | supplied as a Terraform variable |

Do not put email addresses, credentials, or other secrets in resource tags.
