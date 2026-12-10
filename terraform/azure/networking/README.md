# Networking root

This root creates the Phase 2 Azure networking foundation in the lab resource
group created by the bootstrap root.

## Address plan

| Network | CIDR | Purpose |
| --- | --- | --- |
| VNet | `10.40.0.0/16` | Entire lab network |
| AKS nodes | `10.40.0.0/22` | AKS nodes and Azure CNI Overlay infrastructure |
| Internal ingress | `10.40.4.0/24` | Internal load-balancer frontends |
| Private endpoints | `10.40.5.0/24` | Private Link endpoints |

Each subnet has a dedicated NSG. The AKS and ingress subnets explicitly retain
Azure default outbound access until Phase 3 creates the AKS Standard Load
Balancer and its managed outbound path. This avoids a NAT Gateway, whose fixed
monthly charge is disproportionate to the lab's budget. The private-endpoint
subnet has default outbound access disabled.

NSG flow logs are intentionally deferred until the observability phase to avoid
creating a Log Analytics workspace and recurring ingestion costs prematurely.

## State and deployment

State key: `stryderazure/networking.tfstate`.

The Azure workflow plans this root on pull requests and applies it only from
`main` through the protected `azure-lab` environment. This root depends on the
bootstrap root and must be destroyed before bootstrap.
