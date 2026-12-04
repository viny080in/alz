# Terraform workflow

The project has three independent state keys in the persistent Azure Blob container:

| Stack | Directory | State key | Lifecycle |
|---|---|---|---|
| Bootstrap | `terraform/bootstrap` | `bootstrap.tfstate` | Retain; not exposed as a pipeline action |
| DNS | `terraform/dns` | `dns.tfstate` | Retain for the demo month |
| Landing zone | `terraform/landing-zone` | `landing-zone.tfstate` | Create and destroy on demand |

The root `azure-pipelines.yml` is manual-only. Select `dns` or `landing-zone`, then `plan`, `apply`, or `destroy`. Run `plan` first and inspect its output. Apply and destroy are separate runs and require setting **Confirm apply or destroy** to `true`; Terraform recalculates the plan during those runs. Destroy is rejected for DNS; the bootstrap stack is not selectable.

## Azure DevOps prerequisites

1. Create an Azure Resource Manager service connection named `azure-rm-connection` with access to the subscription. If you use another name, update the `azureSubscription` input in the pipeline YAML.
2. Grant its service principal `Storage Blob Data Contributor` on the `tfstate` container in `rg-demo-tfstate` / `alzstate1d5hrlzr`. Subscription-level `Contributor` alone does not grant Blob data access.
3. Add the pipeline variable `adminSshPublicKey` with the VM's OpenSSH public key. It is not a secret; never store or provide the matching private key.
4. Ensure the pipeline identity has permission to manage the DNS and landing-zone resources. The pipeline uses Azure CLI authentication for Terraform and does not create role assignments.

The hosted agent downloads the pinned Terraform version and verifies its SHA-256 checksum. The pipeline does not run automatically on commits. The private DNS zone and bootstrap state are never destroyed by this pipeline.
