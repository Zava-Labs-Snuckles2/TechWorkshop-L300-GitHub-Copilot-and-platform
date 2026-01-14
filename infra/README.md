# ZavaStorefront - Azure Infrastructure

This document describes the Azure infrastructure for the ZavaStorefront application, including deployment instructions and architecture overview.

## Architecture Overview

The ZavaStorefront application is deployed to Azure using the following components:

- **Resource Group**: `rg-zavastore-dev-eastus2` - Contains all infrastructure resources
- **Azure Container Registry (ACR)**: Stores Docker container images (Basic SKU)
- **App Service Plan**: Linux-based plan for container hosting (B1 SKU)
- **Web App for Containers**: Hosts the containerized ASP.NET Core application
- **Application Insights**: Monitors application performance and telemetry
- **Azure OpenAI Service**: Provides access to GPT-4 and GPT-4o models via API
- **Managed Identity**: System-assigned identity for secure ACR access (no passwords)

## Prerequisites

Before deploying, ensure you have:

1. **Azure CLI** installed ([Install Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli))
2. **Azure Developer CLI (azd)** installed ([Install azd](https://learn.microsoft.com/azure/developer/azure-developer-cli/install-azd))
3. **Azure Subscription** with appropriate permissions
4. **Git** for version control

Optional:
- **Docker Desktop** (for local testing, not required for deployment)
- **Visual Studio Code** with Azure extensions

## Deployment Instructions

### Option 1: Deploy using Azure Developer CLI (Recommended)

The simplest way to deploy the entire infrastructure and application:

```bash
# 1. Log in to Azure
azd auth login

# 2. Initialize the environment (first time only)
azd init

# 3. Preview the deployment (validation)
azd provision --preview

# 4. Provision infrastructure and deploy application
azd up
```

The `azd up` command will:
- Create the resource group
- Deploy all Bicep templates
- Build the Docker image using cloud-based ACR build
- Deploy the container to App Service
- Configure Application Insights monitoring

### Option 2: Deploy using Bicep directly

If you prefer more control over the deployment:

```bash
# 1. Log in to Azure
az login

# 2. Create resource group
az group create \
  --name rg-zavastore-dev-eastus2 \
  --location eastus2

# 3. Validate the deployment
az deployment group what-if \
  --name main \
  --resource-group rg-zavastore-dev-eastus2 \
  --template-file infra/main.bicep \
  --parameters infra/main.bicepparam

# 4. Deploy the infrastructure
az deployment group create \
  --name main \
  --resource-group rg-zavastore-dev-eastus2 \
  --template-file infra/main.bicep \
  --parameters infra/main.bicepparam

# 5. Get ACR name from deployment output
ACR_NAME=$(az deployment group show \
  --resource-group rg-zavastore-dev-eastus2 \
  --name main \
  --query 'properties.outputs.acrName.value' \
  --output tsv)

# 6. Build and push Docker image to ACR (cloud-based, no local Docker required)
az acr build \
  --registry $ACR_NAME \
  --image zavaStorefront:latest \
  --file ./src/Dockerfile \
  ./src

# 7. Get Web App name
WEB_APP_NAME=$(az deployment group show \
  --resource-group rg-zavastore-dev-eastus2 \
  --name main \
  --query 'properties.outputs.webAppName.value' \
  --output tsv)

# 8. Verify deployment
az webapp show \
  --name $WEB_APP_NAME \
  --resource-group rg-zavastore-dev-eastus2 \
  --query 'defaultHostName' \
  --output tsv
```

### Option 3: Deploy using GitHub Actions

For CI/CD automation:

1. **Set up GitHub secrets** in your repository:
   - `AZURE_CLIENT_ID`: Service Principal Client ID
   - `AZURE_TENANT_ID`: Azure AD Tenant ID
   - `AZURE_SUBSCRIPTION_ID`: Azure Subscription ID

2. **Configure OIDC** for GitHub Actions ([Setup Guide](https://docs.github.com/actions/deployment/security-hardening-your-deployments/configuring-openid-connect-in-azure))

3. **Push to main or dev branch** to trigger automatic deployment:
   ```bash
   git add .
   git commit -m "Deploy infrastructure"
   git push origin main
   ```

The GitHub Actions workflow (`.github/workflows/deploy.yml`) will:
- Provision infrastructure using Bicep
- Build Docker image in Azure (cloud-based)
- Deploy to App Service
- Run smoke tests

## Infrastructure Details

### Security Features

- **No password-based authentication**: ACR uses managed identity with AcrPull role
- **HTTPS only**: All web traffic forced to HTTPS
- **TLS 1.2+**: Minimum TLS version enforced
- **Managed Identity**: System-assigned identity for secure resource access
- **Key Vault**: Secrets managed in Azure Key Vault (for AI Foundry)
- **Soft Delete & Purge Protection**: Enabled on Key Vault

### Cost Optimization

The infrastructure uses development-appropriate SKUs to minimize costs:

| Resource | SKU | Estimated Monthly Cost |
|----------|-----|----------------------|
| Azure Container Registry | Basic | ~$5 |
| App Service Plan (Linux) | B1 | ~$13 |
| Application Insights | Pay-as-you-go | ~$2-5 |
| Storage Account | Standard LRS | ~$1-2 |
| Azure AI Foundry | Basic | Variable (pay-per-use) |
| **Total** | | **~$21-25/month** |

> **Note**: Costs are estimates. Actual costs depend on usage. AI Foundry costs vary based on model usage.

### Monitoring & Observability

- **Application Insights**: Automatic telemetry collection for:
  - Request tracking
  - Dependency monitoring
  - Exception logging
  - Performance metrics
  - Custom events

- **Log Analytics**: Centralized logging for all resources
- **Container Logs**: Available through App Service diagnostics

Access monitoring:
```bash
# View Application Insights in Azure Portal
az monitor app-insights component show \
  --app appi-zavastore-dev-eastus2 \
  --resource-group rg-zavastore-dev-eastus2
```

## Infrastructure as Code Structure

```
infra/
├── main.bicep                 # Main orchestration template
├── main.bicepparam           # Environment parameters
└── modules/
    ├── acr.bicep             # Azure Container Registry
    ├── appServicePlan.bicep  # Linux App Service Plan
    ├── webApp.bicep          # Web App for Containers
    ├── appInsights.bicep     # Application Insights
    └── foundry.bicep         # Azure AI Foundry
```

## Managing the Deployment

### Update Infrastructure

To update infrastructure after making changes to Bicep files:

```bash
# Validate changes
azd provision --preview

# Apply changes
azd provision
```

### Update Application

To deploy a new version of the application:

```bash
# Option 1: Using azd
azd deploy

# Option 2: Using ACR build
az acr build \
  --registry <ACR_NAME> \
  --image zavaStorefront:v2 \
  ./src
```

### View Deployment Outputs

```bash
# View all outputs
az deployment group show \
  --name main \
  --resource-group rg-zavastore-dev-eastus2 \
  --query 'properties.outputs'

# Get specific output (e.g., Web App URL)
az deployment group show \
  --name main \
  --resource-group rg-zavastore-dev-eastus2 \
  --query 'properties.outputs.webAppUrl.value' \
  --output tsv
```

### Clean Up Resources

To delete all resources and avoid ongoing costs:

```bash
# Using azd
azd down

# Or using Azure CLI
az group delete \
  --name rg-zavastore-dev-eastus2 \
  --yes \
  --no-wait
```

## Troubleshooting

### Container fails to start

Check container logs:
```bash
az webapp log tail \
  --name <WEB_APP_NAME> \
  --resource-group rg-zavastore-dev-eastus2
```

### ACR authentication issues

Verify managed identity role assignment:
```bash
az role assignment list \
  --scope /subscriptions/<SUBSCRIPTION_ID>/resourceGroups/rg-zavastore-dev-eastus2/providers/Microsoft.ContainerRegistry/registries/<ACR_NAME>
```

### Deployment validation errors

Review what-if output before deploying:
```bash
az deployment group what-if \
  --resource-group rg-zavastore-dev-eastus2 \
  --template-file infra/main.bicep \
  --parameters infra/main.bicepparam
```

## Additional Resources

- [Azure App Service Documentation](https://docs.microsoft.com/azure/app-service/)
- [Azure Container Registry Documentation](https://docs.microsoft.com/azure/container-registry/)
- [Azure Developer CLI Documentation](https://learn.microsoft.com/azure/developer/azure-developer-cli/)
- [Bicep Documentation](https://docs.microsoft.com/azure/azure-resource-manager/bicep/)
- [Application Insights Documentation](https://docs.microsoft.com/azure/azure-monitor/app/app-insights-overview)

## Support

For issues or questions:
1. Check [GitHub Issues](https://github.com/Zava-Labs-Snuckles2/TechWorkshop-L300-GitHub-Copilot-and-platform/issues)
2. Review Azure resource health in the [Azure Portal](https://portal.azure.com)
3. Check Application Insights for runtime errors
