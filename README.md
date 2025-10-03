# Azure VNet Terraform Project

This project provisions an Azure Virtual Network (VNet) with one or more subnets. It uses the official `hashicorp/azurerm` provider and authenticates via the Azure CLI context by default.

## Prerequisites
- Azure subscription access
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
- [Terraform](https://developer.hashicorp.com/terraform/downloads)

## Authenticate and select subscription
```bash
az login
# If you have multiple subscriptions, set the active one:
az account set --subscription "<SUBSCRIPTION_ID_OR_NAME>"
```

## Project structure
- `providers.tf`: Terraform and provider versions + provider config
- `variables.tf`: Input variables for region, names, address spaces, subnets, tags
- `main.tf`: Resources for resource group, VNet, and subnets
- `outputs.tf`: Useful outputs
- `example.tfvars`: Example configuration (copy to `terraform.tfvars` and edit)

## Configure inputs
Copy the example and customize values:
```bash
cp example.tfvars terraform.tfvars
```
Edit `terraform.tfvars` as needed (resource group name, location, VNet and subnets).

## Initialize
```bash
terraform init
```

## Validate (optional)
```bash
terraform validate
```

## Plan
```bash
terraform plan -var-file=terraform.tfvars
```

## Apply
```bash
terraform apply -var-file=terraform.tfvars
```
Add `-auto-approve` to skip the prompt if desired.

## Outputs
```bash
terraform output
```

## Destroy
```bash
terraform destroy -var-file=terraform.tfvars
```
