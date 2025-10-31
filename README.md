# Azure Private Link for Neo4j Aura Integration

This Terraform project provisions an Azure Virtual Network (VNet) with subnets and creates a **Private Endpoint** to securely connect to **Neo4j Aura** (Neo4j's Database-as-a-Service) over Azure's private network backbone.

## What is Azure Private Link?

Azure Private Link enables private connectivity from your Azure Virtual Network to Azure Platform-as-a-Service (PaaS) services, customer services, or Microsoft partner services **without exposing traffic to the public internet**.

**Key Benefits:**
- **Enhanced Security**: Traffic never leaves Microsoft's private network
- **Lower Latency**: Direct connection without internet routing
- **Simplified Network Architecture**: No need for complex VPN or ExpressRoute setups
- **Compliance**: Meets strict security and compliance requirements

## Neo4j Aura Integration

This project specifically creates a private endpoint connection to Neo4j Aura, which provides:
- **Private Access**: Connect to your Neo4j database instances privately
- **Secure Communication**: All traffic between your applications and Aura stays within Azure's network
- **Simplified Connectivity**: Use private IP addresses instead of public endpoints

## Architecture Overview

```
Your Application (VNet) → Private Endpoint → Neo4j Aura Service
                                ↓
                       (Private Network - No Internet Exposure)
```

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
- `variables.tf`: Input variables for region, names, address spaces, subnets, tags, private endpoint, and **Private DNS zone** configuration
- `main.tf`: Resources including:
  - Resource Group
  - Virtual Network (VNet)
  - Subnets
  - **Private Endpoint** for Neo4j Aura connection
  - **Private DNS Zone** for Neo4j Aura
  - **DNS A Record** pointing to the private endpoint
  - **DNS Zone to VNet Link** for name resolution
- `outputs.tf`: Useful outputs including private endpoint details, private IP addresses, and DNS zone information
- `terraform.tfvars`: Configuration values including private endpoint and DNS settings 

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

## Important Outputs

After deployment, the following outputs are particularly important for connecting to Neo4j Aura:

### Network & Connectivity
- **`private_endpoint_private_ip`**: The private IP address you will use to connect to your Neo4j Aura instance
- **`private_endpoint_id`**: The Azure resource ID of the private endpoint
- **`neo4j_aura_dns_name`**: The full DNS name for connecting (e.g., `*.production-orch-<id>.neo4j.io`)

### DNS Resolution
- **`private_dns_zone_name`**: The name of your private DNS zone
- **`aura_connection_resource_alias`**: The Neo4j Aura service alias being connected to

**Example Output:**
```bash
private_endpoint_private_ip = "10.100.1.4"
neo4j_aura_dns_name = "*.production-orch-<id>.neo4j.io"
private_dns_zone_name = "production-orch-<id>.neo4j.io"
```

## Usage with Neo4j Aura

### 1. Deploy the Complete Infrastructure
```bash
terraform apply -var-file=terraform.tfvars
```

### 2. Get Connection Information
```bash
# Get the private IP address
terraform output private_endpoint_private_ip

# Get the DNS name for your Aura instance
terraform output neo4j_aura_dns_name

# Get the private DNS zone name
terraform output private_dns_zone_name
```

### 3. Configure Your Application

**Option A: Use the DNS name (Recommended)**
```bash
# Use the DNS name which will resolve to the private IP
neo4j://<dbid>.production-orch-<id>.neo4j.io:7687
```

**Option B: Use the direct private IP**
```bash
# Use the private IP directly
neo4j://10.100.1.4:7687
```

### 4. Update Connection Strings

Replace your public Neo4j Aura connection strings with the private DNS name or IP address. For example:

**Before (Public):**
```
neo4j://<dbid>.databases.neo4j.io:7687
```

**After (Private):**
```
neo4j://<dbid>.production-orch-<id>.neo4j.io:7687
```

### 5. Verify DNS Resolution

From a VM in your virtual network, verify that the DNS name resolves correctly:
```bash
nslookup production-orch-<id>.neo4j.io
```

## Complete Example
```bash
terraform output
```

## Destroy
```bash
terraform destroy -var-file=terraform.tfvars
```