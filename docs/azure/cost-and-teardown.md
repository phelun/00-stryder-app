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
5. Destroy workload resources, then the `networking` Terraform root.
6. Confirm no unattached disks, public IPs, snapshots or Log Analytics resources remain.
7. Preserve remote state until all dependent roots have been removed and verified.
8. Destroy the `bootstrap` root last, then remove its local migration state securely.

The state account and container use Terraform `prevent_destroy`. Remove those
two lifecycle protections only during an intentional final teardown, after all
other roots have been destroyed and the state has been backed up.

## State account network exception

The state account currently exposes its TLS endpoint so GitHub-hosted runners
can reach it. Anonymous container access, shared access keys and local users are
disabled; blob access requires Microsoft Entra RBAC. The inline scanner
exceptions also document deliberate lab tradeoffs: LRS instead of geo-redundant
replication, platform encryption instead of a customer-managed key, and no
dedicated Queue/Blob diagnostics. Move the workflow to a network-connected
self-hosted runner before adding a private endpoint and denying public traffic.

Before every destroy, save a reviewed plan and confirm that the active Azure
subscription ID is `bb60c43f-ca96-49b6-8a00-908edcd17a4a`.
