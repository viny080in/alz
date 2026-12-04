# Terraform state bootstrap

This configuration creates the persistent state resource group, Storage Account, and private blob container. It uses local state for the first apply, then migrates that state into Azure Storage.

1. Sign in to Azure CLI and select the intended subscription:

   ```powershell
   az login
   az account set --subscription "<subscription-id>"
   ```
2. From this directory, initialize and apply with the subscription ID:

   ```powershell
   $env:TF_VAR_subscription_id = "<subscription-id>"
   terraform init
   terraform plan
   terraform apply
   ```

3. Copy `backend.tf.example` to `backend.tf`. Replace the storage account placeholder with the `state_storage_account_name` output.
4. Migrate the local bootstrap state:

   ```powershell
   terraform init -migrate-state
   ```

Keep the bootstrap resources and migrated state. Do not run `terraform destroy` for this configuration. Local state can contain sensitive values; it is ignored by Git and must not be shared or committed.

The Azure identity needs permission to create the bootstrap resources and `Storage Blob Data Contributor` access to the state container for remote state operations.
