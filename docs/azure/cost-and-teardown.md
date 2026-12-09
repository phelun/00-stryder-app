# Azure lab cost and teardown guidance

## Cost guardrails

- Monthly budget amount: `45` in the subscription billing currency.
- Configure forecast and actual-cost notifications during Phase 1.
- A budget sends alerts; it does not stop or delete resources.
- Review Azure Cost Management after every phase.
- Keep node count, VM size and optional platform components configurable.
- Do not leave Azure Front Door Premium or AKS running when the lab is idle if
  their ongoing cost is not intended.

## Expected paid resources

The main recurring cost drivers will be AKS worker virtual machines and disks,
Azure Front Door Premium, load balancers and public IP processing, ACR storage,
Log Analytics ingestion and retention, and DNS zones. Private Link, outbound
traffic and image storage can add usage charges. Exact costs must be checked with
Azure Pricing Calculator and Infracost before each phase is applied.

## Teardown order

1. Remove Front Door routes, custom domains and private endpoint connections.
2. Destroy the `edge` Terraform root.
3. Uninstall application, Vault, Istio and cert-manager releases.
4. Remove Kubernetes load-balancer services and their Azure load balancers.
5. Destroy the `foundation` Terraform root, including AKS, ACR and networking.
6. Confirm no unattached disks, public IPs, snapshots or Log Analytics resources remain.
7. Preserve remote state until all dependent roots have been removed and verified.
8. Destroy the `bootstrap` root last, then remove its local migration state securely.

Before every destroy, save a reviewed plan and confirm that the active Azure
subscription ID is `bb60c43f-ca96-49b6-8a00-908edcd17a4a`.
