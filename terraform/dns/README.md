# Persistent demo DNS

This stack creates `rg-demo-private-dns` and the `demo.internal` Private DNS zone in `centralindia`. It uses the existing Azure Blob state container with the separate state key `dns.tfstate`.

The resource group and zone are retained for the demo month. The landing-zone stack owns the temporary VNet link and A records so they can be removed with the temporary workload.

The bootstrap user and the Azure DevOps pipeline identity must have access to the state container. The pipeline identity also needs permission to manage the DNS resource group and zone.
