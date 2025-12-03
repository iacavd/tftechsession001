# Azure DevOps + Terraform: Windows 11 Training VM

This repo demonstrates how to use **Terraform with Azure Verified Modules (AVM)** from an Azure DevOps pipeline to deploy a fully configured Windows 11 25H2 lab VM in West Europe. The sample is intentionally verbose with comments to help students understand Terraform structure, pipelines, and secret handling.

## What the configuration builds

* A dynamically named resource group in `westeurope`
* A virtual network, subnet, public IP, and network security group that allows RDP (port 3389) from any source (for classroom purposes only)
* A Windows 11 25H2 VM sized `Standard_D2as_v5` with local administrator credentials supplied via Azure DevOps secure variables
* A storage account that receives diagnostics from the VM
* Outputs that print the resource group name, VM name, and public IP after `terraform apply`

## File layout

```
provider.tf   # Provider versions and azurerm features block
variables.tf  # Input variables with secure fields for admin credentials
locals.tf     # Naming convention, tags, and random suffix generator
main.tf       # Azure Verified Modules wiring the network, VM, and diagnostics
outputs.tf    # Friendly outputs surfaced in pipeline logs
azure-pipelines.yml  # CI/CD pipeline that runs terraform fmt/validate/plan/apply
```

## Using Azure Verified Modules (AVM)

The configuration leans on the **Azure-maintained AVM modules** so learners can see a modular approach without authoring every resource by hand. Key modules used:

* `Azure/avm-res-resources-resourcegroup/azurerm` – creates the resource group
* `Azure/avm-res-network-virtualnetwork/azurerm` – virtual network and subnet
* `Azure/avm-res-network-networksecuritygroup/azurerm` – NSG with an RDP rule
* `Azure/avm-res-network-publicipaddress/azurerm` – static public IP
* `Azure/avm-res-network-networkinterface/azurerm` – NIC with NSG/PIP association
* `Azure/avm-res-storage-storageaccount/azurerm` – diagnostics storage account
* `Azure/avm-res-compute-virtualmachine/azurerm` – Windows 11 VM using marketplace image `microsoftwindowsdesktop/windows-11/win11-25h2-pro`

> The only native (non-module) resource is `azurerm_monitor_diagnostic_setting`, which attaches VM diagnostics to the storage account.

## Variables and secrets

Sensitive values (`admin_username`, `admin_password`) are **not** hardcoded. Define them as secret variables in Azure DevOps:

1. Open **Pipelines → Library → Variable groups**.
2. Create a group named `terraform-secrets` (or another name) and add:
   * `TF_ADMIN_USERNAME` (secret)
   * `TF_ADMIN_PASSWORD` (secret)
3. Link the variable group to the pipeline.

The pipeline maps those variables to Terraform via environment variables so they never appear in plain text inside the repo.

## Azure DevOps pipeline flow

The pipeline assumes an existing Azure service connection (named `azure-sp-connection` in the sample) with access to the subscription. It also expects an Environment named `training` to gate `terraform apply` with a manual approval.

Pipeline stages:

1. **Validate**
   * Install Terraform 1.8.x
   * Run `terraform fmt -check`, `terraform init`, and `terraform validate`
2. **Plan**
   * Generates a plan file using the secure admin credentials
   * Publishes the plan as an artifact for review
3. **Apply** (requires Environment approval)
   * Reuses the saved plan and applies it to Azure

## Running locally (for instructors or students)

1. Install [Terraform](https://developer.hashicorp.com/terraform/downloads) 1.6 or later.
2. Install the Azure CLI and authenticate:
   ```bash
   az login
   az account set --subscription <subscription-id>
   ```
3. Clone this repo and create a `terraform.tfvars` file (never commit this) with your secrets:
   ```hcl
   admin_username = "localadmin"
   admin_password = "SuperSecretPassword!123"
   ```
4. Initialize and validate:
   ```bash
   terraform init
   terraform fmt
   terraform validate
   ```
5. Deploy:
   ```bash
   terraform apply
   ```
6. Note the `virtual_machine_public_ip` output and connect via RDP. Remember to **destroy** lab resources when finished:
   ```bash
   terraform destroy
   ```

## Security callouts

* RDP is open to all sources for demonstration only. In production, replace `*` with a specific IP range.
* Secrets live in Azure DevOps variable groups and are never printed to logs.
* Resource names include a random suffix to avoid collisions when multiple students deploy in the same subscription.

## Troubleshooting tips

* If module downloads fail, check that outbound HTTPS is allowed to `registry.terraform.io`.
* Storage account names must be globally unique; the random suffix in `locals.tf` handles this, but if you see name conflicts, rerun `terraform apply`.
* Use `terraform state list` to inspect created objects and `terraform taint` to force recreation during demos.

## Cleanup reminder

Always run `terraform destroy` (or allow the Apply stage to be skipped) after the classroom exercise to avoid unexpected Azure costs.
