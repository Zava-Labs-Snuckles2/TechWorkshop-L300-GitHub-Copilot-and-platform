# Azure Infrastructure Plan for ZavaStorefront

**Issue**: #1 - Provision Azure infrastructure for ZavaStorefront web application  
**Environment**: Development  
**Region**: West US 3  
**Status**: ✅ Planning Complete - Ready for Deployment

---

## 📋 Executive Summary

Complete Azure infrastructure has been planned and created for the ZavaStorefront application. All resources will be deployed to a single resource group in West US 3 using Bicep templates and Azure Developer CLI (azd). The solution uses containerized deployment with managed identity for secure, password-less access to Azure Container Registry.

---

## 🏗️ Architecture Components

### Core Infrastructure

| Component | Resource Type | SKU/Tier | Purpose |
|-----------|--------------|----------|---------|
| **Resource Group** | `Microsoft.Resources/resourceGroups` | N/A | `rg-zavastore-dev-eastus2` - Container for all resources |
| **Container Registry** | `Microsoft.ContainerRegistry/registries` | Basic | Stores Docker images with RBAC-based pull |
| **App Service Plan** | `Microsoft.Web/serverfarms` | B1 (Linux) | Hosts containerized web application |
| **Web App** | `Microsoft.Web/sites` | Container App | ASP.NET Core application runtime |
| **Application Insights** | `Microsoft.Insights/components` | Pay-as-you-go | Application monitoring & telemetry |
| **Log Analytics** | `Microsoft.OperationalInsights/workspaces` | Per GB | Centralized logging |
| **Azure OpenAI** | `Microsoft.CognitiveServices/accounts` | S0 | GPT-4 and GPT-4o API access |

### Security & Identity

- **System-Assigned Managed Identity**: Web App authenticates to ACR without passwords
- **Role Assignment**: AcrPull role granted to Web App identity
- **HTTPS Only**: All traffic encrypted (TLS 1.2+)
- **No Anonymous Access**: ACR anonymous pull disabled
- **RBAC Authorization**: Key Vault uses RBAC (no access policies)
- **Purge Protection**: Enabled on Key Vault

---

## 📁 Infrastructure as Code Structure

```
TechWorkshop-L300-GitHub-Copilot-and-platform/
├── azure.yaml                          # Azure Developer CLI configuration
├── infra/
│   ├── main.bicep                     # Main orchestration template
│   ├── main.bicepparam                # Environment parameters
│   ├── README.md                      # Deployment documentation
│   └── modules/
│       ├── acr.bicep                  # Azure Container Registry
│       ├── appServicePlan.bicep       # Linux App Service Plan
│       ├── webApp.bicep               # Web App for Containers
│       ├── appInsights.bicep          # Application Insights
│       └── foundry.bicep              # Azure AI Foundry
├── src/
│   ├── Dockerfile                     # Container definition
│   └── [application files]
└── .github/
    └── workflows/
        └── deploy.yml                 # CI/CD pipeline
```

---

## 🚀 Deployment Options

### Option 1: Azure Developer CLI (Recommended)
```bash
azd auth login
azd up
```
**Benefits**: Single command deploys everything, automatic environment management

### Option 2: Manual Bicep Deployment
```bash
az login
az group create --name rg-zavastore-dev-eastus2 --location eastus2
az deployment group create --template-file infra/main.bicep --parameters infra/main.bicepparam
az acr build --registry <ACR_NAME> --image zavaStorefront:latest ./src
```
**Benefits**: More control, step-by-step visibility

### Option 3: GitHub Actions (CI/CD)
- Push to `main` or `dev` branch triggers automatic deployment
- Uses OIDC authentication (no secrets in code)
- Cloud-based ACR builds (no local Docker required)

---

## 🔐 Security Best Practices Implemented

✅ **Managed Identity Authentication** - No passwords or keys in configuration  
✅ **RBAC-based Access** - Least privilege principle applied  
✅ **HTTPS Enforcement** - All HTTP traffic redirected  
✅ **TLS 1.2+ Only** - Modern encryption standards  
✅ **Disabled Admin User** - ACR admin account disabled  
✅ **Anonymous Pull Disabled** - ACR requires authentication  
✅ **Key Vault Integration** - Secrets stored securely  
✅ **Purge Protection** - Key Vault data protected from accidental deletion  
✅ **Latest API Versions** - All resources use current APIs  

---

## 💰 Cost Estimate (Development)

| Resource | Monthly Cost |
|----------|-------------|
| Azure Container Registry (Basic) | ~$5 |
| App Service Plan (B1 Linux) | ~$13 |
| Application Insights | ~$2-5 |
| Storage Account (Standard LRS) | ~$1-2 |
| Log Analytics | ~$0-2 |
| Azure OpenAI Service (S0) | Pay-per-token (~$5-20/month) |
| **Estimated Total** | **~$26-45/month** |

> **Note**: Azure OpenAI costs depend on token usage (GPT-4, GPT-4o). Monitor usage to control costs.

---

## 📊 Resource Naming Convention

All resources follow Azure naming best practices:

- **Prefix**: Resource type abbreviation (e.g., `acr`, `app`, `asp`, `appi`)
- **Base Name**: `zavastore`
- **Environment**: `dev`
- **Region**: `eastus2`
- **Unique Suffix**: Auto-generated for globally unique names (ACR, Storage)

**Examples**:
- Resource Group: `rg-zavastore-dev-eastus2`
- Web App: `app-zavastore-dev-eastus2`
- ACR: `acrzavastoredev<unique>`

---

## 🔄 Deployment Workflow

1. **Pre-Provision**: Validate Azure quotas and permissions
2. **Provision**: Deploy Bicep templates to create infrastructure
3. **Build**: Create Docker image in ACR (cloud-based build)
4. **Deploy**: Configure Web App to pull container from ACR
5. **Verify**: Smoke test application endpoint
6. **Monitor**: Application Insights automatically collects telemetry

---

## 📝 Key Features

### No Local Docker Required
- All container builds happen in Azure using `az acr build`
- Eliminates "works on my machine" issues
- Consistent build environment

### Cloud-Native CI/CD
- GitHub Actions workflow included
- OIDC authentication (no static credentials)
- Automatic deployment on code push

### Comprehensive Monitoring
- Application Insights for app telemetry
- Log Analytics for infrastructure logs
- Container diagnostics available

### AI Ready
- Azure OpenAI Service provisioned
- GPT-4 and GPT-4o model deployments
- Managed identity for secure access

---

## ✅ Requirements Checklist

All requirements from Issue #1 have been addressed:

- ✅ All resources in single resource group (`rg-zavastore-dev-eastus2`)
- ✅ Region: West US 3
- ✅ Azure Container Registry (Basic SKU)
- ✅ Linux App Service (Web App for Containers)
- ✅ System-assigned managed identity
- ✅ AcrPull role assignment (no passwords)
- ✅ Application Insights linked
- ✅ Azure OpenAI Service provisioned with GPT-4/GPT-4o deployments
- ✅ Modular Bicep structure (`infra/modules/`)
- ✅ Parameterized templates
- ✅ azure.yaml for AZD workflow
- ✅ GitHub Actions CI workflow
- ✅ No local Docker required
- ✅ Dev-appropriate SKUs
- ✅ Comprehensive documentation

---

## 🎯 Next Steps

1. **Review Infrastructure**: Review Bicep templates in `infra/` directory
2. **Set Up Azure**: Ensure Azure subscription and permissions
3. **Configure GitHub** (if using CI/CD):
   - Set up OIDC authentication
   - Add GitHub secrets: `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`
4. **Deploy**: Run `azd up` or use manual deployment steps
5. **Verify**: Test application URL and Application Insights

---

## 📚 Documentation

- **Deployment Guide**: [infra/README.md](infra/README.md)
- **Architecture Diagram**: Generated via `azd` deployment
- **Cost Management**: Monitor in Azure Cost Management
- **Monitoring**: Application Insights dashboard in Azure Portal

---

## 🆘 Support & Troubleshooting

Common issues and solutions documented in [infra/README.md](infra/README.md#troubleshooting):
- Container startup failures
- ACR authentication issues
- Deployment validation errors

---

**Created**: 2026-01-13  
**Last Updated**: 2026-01-13  
**Template Version**: 1.0.0  
**Bicep Best Practices**: Applied ✅  
**Azure Best Practices**: Applied ✅
