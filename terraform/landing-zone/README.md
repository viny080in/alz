# Temporary landing zone

This stack creates `rg-demo-landing-zone` in `centralindia` with VNet `10.20.0.0/24`, a dedicated `/27` subnet for an internal workload-profiles Container Apps environment, a private Ubuntu VM subnet, NSGs, and a temporary VNet link to the retained `demo.internal` zone. It uses the shared Blob state container with the separate `landing-zone.tfstate` key.

The VM has no public IP, password authentication is disabled, and the NSG denies SSH from the VNet. An OpenSSH public key is still required to provision the VM; never provide or commit the private key. With no VPN, peering, or Bastion configured, the VM will not be reachable for SSH.

The Container Apps environment is internal-only and infrastructure-only; no container app is deployed. DNS A records are deferred until actual private service endpoints exist. Destroy this stack after the demo to remove its temporary resources and VNet link while retaining the DNS zone and state storage.
