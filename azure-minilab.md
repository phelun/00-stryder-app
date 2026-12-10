# Azure mini-lab implementation plan

The complete target design is a medium-sized learning lab. Build the inexpensive
core first and add Front Door, Private Link, Istio, and Vault incrementally.

## Phase 0 decisions

- Azure subscription: `enterprise-recruit` (`bb60c43f-ca96-49b6-8a00-908edcd17a4a`)
- Azure region: `uksouth`
- Workload prefix: `stryder-azure`
- Terraform state prefix: `stryderazure`
- Monthly budget amount: `45` in the subscription billing currency
- Repository: `phelun/00-stryder-app`
- Application resources provisioned in Phase 0: none

The budget is a guardrail and notification mechanism, not a hard spending cap.
It will be defined during the Terraform bootstrap phase after notification email
addresses have been supplied.

See [Azure repository structure](terraform/azure/README.md),
[naming and tagging](docs/azure/naming-and-tagging.md), and
[cost and teardown guidance](docs/azure/cost-and-teardown.md).

## Architecture decisions

A few adjustments:
- Use one AKS cluster with dev and prod namespaces.
- Start with one suitably sized node, but make node count and VM size configurable.
- Run PostgreSQL in AKS for learning purposes; it is not production-grade.
- Azure Front Door Premium cannot connect directly to an internal load balancer without an Azure Private Link Service in between. Microsoft reference
- Keep Application Gateway out of the initial build. It duplicates the ingress exercise and increases cost.
- Use Azure CNI Overlay with Cilium, which is Microsoft’s recommended AKS network-policy option. Microsoft reference
- Treat Vault as a learning installation, not a highly available secrets platform.
- Defer the custom domain and Front Door Premium until the application works internally.
- Delegate only a subdomain such as lab.fmbots.io to Azure DNS, leaving the parent domain at GoDaddy. Azure DNS guidance
Implementation phases
Phase 0: Design, cost controls, and repository foundation
- Confirm the Azure subscription and deployment region.
- Choose naming and tagging conventions.
- Set a monthly Azure budget and alerts.
- Decide Terraform state naming.
- Create the repository structure.
- Add pre-commit, TFLint, Checkov and Trivy.
- Document teardown order and expected paid resources.
- No application resources deployed yet.
DONE 
======

Phase 1: Terraform bootstrap and GitHub OIDC
- Create the Terraform state resource group.
- Create the storage account and private state container.
- Enable state locking, versioning and retention.
- Create Microsoft Entra application/service principal or managed identity.
- Configure GitHub federated credentials.
- Assign narrowly scoped Azure roles.
- Add Terraform validation, plan and protected apply workflows.
Acceptance check:
- A pull request produces a Terraform plan.
- An approved workflow can authenticate without Azure client secrets.
- Remote state works.
DONE 
======

Phase 2: Azure networking foundation
- Create resource groups.
- Create VNet 10.40.0.0/16.
- Create subnets for:
  - AKS nodes
  - ingress/internal load balancer
  - private endpoints
- Add NSGs and subnet associations.
- Define outbound connectivity.
- Add diagnostics where useful.
- Do not create Application Gateway yet.
Acceptance check:
- Subnets and NSGs exist with the expected CIDRs.
- Required outbound Azure and container-registry connectivity works.


Phase 3: ACR and minimal AKS
- Create Azure Container Registry.
- Create AKS using:
  - Azure CNI Overlay
  - Cilium dataplane
  - OIDC issuer
  - Azure Workload Identity
  - private nodes
  - configurable node size/count
- Grant the kubelet identity AcrPull.
- Connect kubectl.
- Create dev and prod namespaces.
Acceptance check:
- Node becomes Ready.
- A test image can be pulled from ACR.
- Both namespaces exist.
Phase 4: Three-tier application
- Build a minimal NGINX frontend.
- Build a Python API.
- Deploy PostgreSQL as a StatefulSet with a PVC.
- Seed sample inventory data.
- Create one Helm chart with separate dev/prod values.
- Initially provide disposable database credentials through Kubernetes Secrets.
- Access the frontend with kubectl port-forward.
Acceptance check:
- Both environments display data queried from their respective databases.
- Dev and prod use separate services, credentials and storage.
Phase 5: CI/CD build and deployment
- Build frontend and API images in GitHub Actions.
- Scan images with Trivy.
- Push immutable images to ACR.
- Deploy images by digest to dev.
- Add application smoke tests.
- Add an approved promotion workflow that deploys the same digests to prod.
Acceptance check:
- The exact image digest tested in dev is promoted to prod.
- Smoke tests query PostgreSQL rather than merely checking HTTP status.
Phase 6: Kubernetes NetworkPolicy
- Apply default-deny ingress and egress.
- Permit:
  - DNS
  - ingress to frontend
  - frontend to API
  - API to PostgreSQL
- Prevent dev-to-prod application traffic.
- Add policy tests using temporary diagnostic pods.
Acceptance check:
- Valid application flows work.
- Dev cannot connect to prod PostgreSQL.
- Unauthorised traffic is denied.
Phase 7: Vault integration
- Install Vault and Agent Injector in a dedicated namespace.
- Enable internal TLS.
- Configure Kubernetes authentication.
- Create separate dev and prod Vault roles and policies.
- Seed disposable database credentials outside Git.
- Inject credentials into API pods as files.
- Remove the original database Kubernetes Secrets.
Acceptance check:
- Each API reads its own database credentials from an injected file.
- The dev service account cannot read the prod Vault path.
Phase 8: Istio service mesh
- Install a minimal Istio profile.
- Add frontend and API workloads to the mesh.
- Enable strict mTLS incrementally.
- Deploy an internal Istio ingress gateway.
- Configure host-based routing for dev and prod.
- Extend NetworkPolicies for Istio control-plane traffic.
Acceptance check:
- Both applications route through the internal gateway.
- mTLS is enforced.
- Direct unauthorised cross-environment access fails.
Phase 9: Azure DNS and origin certificates
- Create the lab.fmbots.io Azure DNS zone.
- Output the assigned Azure nameservers.
- Add lab NS delegation records in GoDaddy.
- Install cert-manager.
- Configure DNS-01 through Azure Workload Identity.
- Start with Let’s Encrypt staging.
- Issue origin certificates for dev and prod.
- Move to the production issuer after validation.
Acceptance check:
- Azure DNS is authoritative for the subdomain.
- Certificate renewal succeeds without stored Azure client secrets.
Phase 10: Front Door and private origin
- Create Azure Front Door Premium.
- Create a Private Link Service in front of the internal Standard Load Balancer.
- Connect Front Door through Private Link.
- Approve the private endpoint connection.
- Configure origin host headers, TLS validation and health probes.
- Add dev/prod routes and custom domains.
- Let Front Door manage browser-facing certificates.
- Keep caching disabled initially.
This private pattern is supported for AKS/internal-load-balancer origins, but only on Front Door Premium. Microsoft architecture

Acceptance check:
- dev.lab.fmbots.io and prod.lab.fmbots.io work over HTTPS.
- The Istio load balancer remains private.
- The origin is inaccessible directly from the internet.
Phase 11: Observability and failure exercise
- Enable Azure Monitor and Container Insights selectively.
- Add useful logs and basic alerts.
- Remove the dev API-to-PostgreSQL allow rule through Git.
- Trace the failure through Front Door, Istio and API logs.
- Confirm prod remains healthy.
- Restore the policy through a pull request.
Acceptance check:
- The failure, diagnosis, remediation commit and successful retest are documented.
Phase 12: Teardown and recovery
- Test state recovery and redeployment.
- Destroy edge resources first.
- Remove platform and workload resources.
- Destroy AKS, networking and ACR.
- Keep the Terraform backend until everything else is gone.
- Remove the backend last.
We should begin with Phase 0, especially cost limits and repository structure, before provisioning anything.
