# Project 2 — Infrastructure as Code (Bicep)

**Difficulty:** Intermediate  
**Cost:** $0.20–$0.50/day if deployed (delete immediately after testing)  
**Time to Deploy:** 3–5 minutes

---

## 🎯 Objective

Deploy an **entire Azure environment** using **Bicep** (Azure's Infrastructure as Code language) instead of clicking the Portal. You'll create a complete infrastructure definition that's version-controlled, repeatable, and production-ready.

This demonstrates how real cloud engineers build and manage infrastructure.

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   Azure Resource Group                  │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │         Virtual Network (VNet)                   │  │
│  │         10.0.0.0/16                              │  │
│  │                                                  │  │
│  │  ┌───────────────────────────────────────────┐  │  │
│  │  │  Subnet (10.0.1.0/24)                     │  │  │
│  │  │                                           │  │  │
│  │  │  ┌─────────────────────────────────────┐ │  │  │
│  │  │  │  Linux VM (Ubuntu 22.04)           │ │  │  │
│  │  │  │  ├─ Network Interface Card (NIC)   │ │  │  │
│  │  │  │  ├─ Private IP: 10.0.1.x           │ │  │  │
│  │  │  │  └─ Public IP (Static)             │ │  │  │
│  │  │  └─────────────────────────────────────┘ │  │  │
│  │  │                                           │  │  │
│  │  └───────────────────────────────────────────┘  │  │
│  │                                                  │  │
│  └──────────────────────────────────────────────────┘  │
│                                                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │   Network Security Group (NSG) Rules            │  │
│  │   • SSH (Port 22): Inbound                      │  │
│  │   • HTTP (Port 80): Inbound                     │  │
│  └──────────────────────────────────────────────────┘  │
│                                                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │   Storage Account (LRS)                         │  │
│  │   └─ For VM diagnostics & backups               │  │
│  └──────────────────────────────────────────────────┘  │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## 📦 Services Deployed

| Service | Purpose | Cost |
|---------|---------|------|
| **Resource Group** | Container for all resources | Free |
| **Virtual Network** | Network for VM isolation | Free |
| **Subnet** | IP address space (10.0.1.0/24) | Free |
| **Network Security Group** | Firewall rules (SSH, HTTP) | Free |
| **Public IP Address** | Static public IP for VM | ~$2.50/month |
| **Network Interface Card** | VM's network adapter | Free |
| **Linux VM** (B2s) | Ubuntu 22.04 compute | ~$0.20/day |
| **Storage Account** | Managed storage for diagnostics | Free tier |

**Total Cost:** ~$0.30–$0.50/day (only while running)

---

## 📂 Project Structure

```
azure-iac-bicep/
├── main.bicep              # Infrastructure definition (Bicep)
├── parameters.json         # Deployment parameters
├── deploy.ps1              # PowerShell deployment script
├── architecture.png        # Visual architecture diagram
└── README.md               # This file
```

---

## 🔑 Key Skills Demonstrated

✅ **Bicep Language**
- Resource declarations
- Variables and functions
- Outputs and dependencies
- String interpolation

✅ **ARM Templates (via Bicep)**
- Understanding ARM template structure
- Resource references
- Symbolic references

✅ **Infrastructure Automation**
- Parameter-driven deployments
- Multi-region support
- Repeatable infrastructure

✅ **Azure Networking**
- Virtual networks and subnets
- Network security groups (firewalls)
- Public/private IP allocation
- Network interfaces

✅ **Resource Dependencies**
- Implicit dependencies (Bicep auto-detects)
- Proper resource ordering
- Inter-resource references

---

## 🚀 Quick Start

### Prerequisites

```powershell
# 1. Install Azure CLI
# Download: https://aka.ms/azure-cli

# 2. Login to Azure
az login

# 3. Verify you're in the right subscription
az account show
```

### Deploy to East US

```powershell
# Navigate to project directory
cd azure-iac-bicep

# Deploy to East US
.\deploy.ps1 -Region eastus -Environment dev
```

### Deploy to West Europe

```powershell
# Deploy to West Europe
.\deploy.ps1 -Region westeurope -Environment prod
```

### What Happens

1. **Validates** your Bicep template
2. **Creates** a Resource Group in the specified region
3. **Deploys** all resources (VNet, Subnet, NSG, VM, Storage, etc.)
4. **Displays** output values (Public IP, VM name, storage account)
5. **Shows** cleanup command when done

---

## 🔧 How to Use

### Deploy and Test

```powershell
# 1. Deploy to East US
.\deploy.ps1 -Region eastus

# 2. Get the public IP from outputs
# Example: 52.170.123.456

# 3. SSH into the VM
ssh azureuser@52.170.123.456

# 4. Verify the VM is running
# Type: uname -a

# 5. Delete resources (IMPORTANT - saves money!)
az group delete --name rg-iac-bicep-dev --yes
```

### Modify Parameters

Edit `parameters.json` to change:

```json
{
  "parameters": {
    "location": {
      "value": "eastus"        // Change region
    },
    "environmentName": {
      "value": "dev"           // Change environment name
    },
    "vmSize": {
      "value": "Standard_B2s"  // Change VM size
    }
  }
}
```

### Scale to Different Regions

```powershell
# Deploy identical infrastructure to multiple regions
.\deploy.ps1 -Region eastus -Environment prod-east
.\deploy.ps1 -Region westeurope -Environment prod-europe

# Each region gets its own Resource Group
# RG names: rg-iac-bicep-prod-east, rg-iac-bicep-prod-europe
```

---

## 📝 Bicep File Breakdown

### 1. **Parameters** (Inputs)

```bicep
param location string              // Azure region
param environmentName string       // Environment identifier
param vmSize string = 'Standard_B2s'  // VM SKU (with default)
```

### 2. **Variables** (Computed Values)

```bicep
var uniqueSuffix = uniqueString(resourceGroup().id)
var storageAccountName = 'storage${uniqueSuffix}'
var vnetName = 'vnet-${environmentName}'
```

Bicep auto-generates unique names to avoid conflicts.

### 3. **Resources** (Infrastructure)

Each resource follows the pattern:

```bicep
resource <logicalName> '<resource-type>@<api-version>' = {
  name: <resource-name>
  location: <azure-region>
  sku: { name: '<sku>' }
  properties: { /* resource-specific settings */ }
}
```

### 4. **Outputs** (Return Values)

```bicep
output publicIPAddress string = publicIP.properties.ipAddress
output vmName string = vm.name
```

These are displayed after deployment succeeds.

---

## 🎓 What Recruiters See

**Not This:**
> "I deployed a VM in Azure by clicking buttons in the Portal."

**But This:**
> "I defined infrastructure in Bicep with automatic resource dependencies, deployed it to multiple regions using parameters, and managed the full infrastructure lifecycle with code."

### Portfolio Presentation Tips

1. **Show the Bicep code** - Highlight resource relationships and variable usage
2. **Explain the parameters** - Show how same template deploys to different regions
3. **Compare to Portal** - "This infrastructure definition is 1 file. Clicking the Portal would be 20 steps."
4. **Discuss automation** - "Infrastructure can now be version-controlled, code-reviewed, and deployed consistently"
5. **Mention cost savings** - "Deploy/destroy infrastructure on demand without manual cleanup"

---

## 🔐 Security Considerations

**Current Implementation:**
- VM password generated from unique suffix (auto-generated, not hardcoded)
- SSH access allowed from anywhere (✅ for demo, ❌ for production)
- Storage account only accepts HTTPS

**Production Improvements:**
- Use SSH keys instead of passwords
- Restrict NSG to specific IP ranges
- Add Azure Key Vault for secrets
- Enable VM encryption
- Add monitoring/alerts

---

## 📊 Cost Management

| Resource | Est. Daily Cost | How to Save |
|----------|-----------------|------------|
| Linux VM (B2s) | $0.18 | Use B1s ($0.10) or stop when not in use |
| Public IP | $0.04 | Delete when not needed |
| Storage | $0.02 | Delete resource group when done |
| **Total** | **~$0.24** | **Delete RG = $0** |

**⚠️ Delete resources immediately after testing!**

```powershell
az group delete --name rg-iac-bicep-dev --yes
```

---

## 🆘 Troubleshooting

### "Template validation failed"
- Check that `main.bicep` syntax is correct
- Verify `parameters.json` has correct parameter names
- Run: `az bicep build main.bicep` to validate syntax

### "Insufficient quota" Error
- Your subscription may not have quota in the selected region
- Try a different region or check Azure Portal → Quotas
- Free tier accounts have quota limits

### "Permission denied" Error
- Make sure you're logged in: `az login`
- Verify you have Contributor role on the subscription
- Check: `az role assignment list --assignee <your-email>`

### SSH Connection Refused
- Wait 5 minutes after deployment (VM is still starting)
- Check NSG allows port 22: `az network nsg rule list --resource-group rg-iac-bicep-dev --nsg-name nsg-dev`
- Verify public IP: `az network public-ip show --resource-group rg-iac-bicep-dev --name pip-dev`

---

## 📚 Learning Resources

- **Bicep Docs:** https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/
- **ARM Template Reference:** https://learn.microsoft.com/en-us/azure/templates/
- **Azure CLI Reference:** https://learn.microsoft.com/en-us/cli/azure/
- **Infrastructure as Code Best Practices:** https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/overview

---

## ✅ Success Criteria

You've completed this project when:

- ✅ Deployed infrastructure to East US using Bicep
- ✅ Deployed the same infrastructure to West Europe with different parameters
- ✅ Connected to the VM via SSH
- ✅ Deleted resources to avoid charges
- ✅ Can explain resource dependencies in your Bicep code
- ✅ Portfolio-ready to discuss IaC benefits

---

## 🎁 Bonus Challenges

1. **Add a second subnet** with different NSG rules
2. **Deploy a load balancer** in front of multiple VMs
3. **Add Azure Monitor** alerts for high CPU
4. **Implement managed identity** for the VM
5. **Create nested Bicep templates** for reusability
6. **Add Marketplace image validation** before deployment
7. **Deploy a storage container** and output connection string

---

## 📄 License

MIT License - Feel free to use this in your portfolio!

---

**Ready? Run this command:**

```powershell
cd azure-iac-bicep
.\deploy.ps1 -Region eastus -Environment dev
```

Happy deploying! 🚀
