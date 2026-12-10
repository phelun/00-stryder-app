# Platform root

This root creates the minimal Phase 3 platform in the existing Phase 2 network:

- Azure Container Registry Basic with Entra authentication only;
- one-node AKS Free tier using Azure CNI Overlay and the Cilium data plane;
- OIDC issuer and Azure Workload Identity;
- nodes without public IP addresses;
- kubelet `AcrPull` access and operator Azure RBAC cluster-admin access.

State key: `stryderazure/platform.tfstate`.

The AKS API server is public in this phase so GitHub-hosted runners and the
operator laptop can reach it. Access still requires Microsoft Entra
authentication and Kubernetes local accounts are disabled. Making the control
plane private requires a network-connected runner and is a later hardening
step.

## One-time prerequisite

The bootstrap root grants the GitHub apply identity `Role Based Access Control
Administrator` only on the lab resource group. An Azure Owner or User Access
Administrator must apply that bootstrap change once before the protected
platform apply can create its narrowly scoped role assignments.

## Connect kubectl

Install Azure CLI, `kubectl`, and `kubelogin`, then run:

```bash
az aks get-credentials \
  --resource-group rg-stryder-azure-lab-uksouth \
  --name aks-stryder-azure-uksouth \
  --overwrite-existing
kubelogin convert-kubeconfig -l azurecli
kubectl get nodes
kubectl get namespaces dev prod
```

The protected platform apply imports a public test image into ACR, applies the
`dev` and `prod` namespaces, schedules a smoke pod from ACR, and waits for that
pod to become Ready.
