# GitHub Actions quickstart: deploy container to Azure App Service

This repo includes a minimal workflow at `.github/workflows/deploy.yml` that:

1. Builds the container image using **Azure Container Registry (ACR) cloud build** (`az acr build`)
2. Updates an **existing** Linux Web App for Containers to run that image

This workflow assumes your infrastructure has already been deployed from `infra/` (it does not provision infra).

## Required GitHub Secret

Create the following repository secret:

- `AZURE_CREDENTIALS` — JSON credentials for a Service Principal with access to your resource group.

### Create the Service Principal (one-time)

Run this locally with Azure CLI (scope it to the target resource group):

```bash
# Set these first
SUBSCRIPTION_ID="<your-subscription-id>"
RESOURCE_GROUP="<your-resource-group-name>"

az ad sp create-for-rbac \
  --name "gh-zavastorefront-deploy" \
  --role contributor \
  --scopes "/subscriptions/${SUBSCRIPTION_ID}/resourceGroups/${RESOURCE_GROUP}" \
  --sdk-auth
```

Copy the JSON output **exactly** into the GitHub secret `AZURE_CREDENTIALS`.

## Required GitHub Variables

Create the following **Repository Variables** (Settings → Secrets and variables → Actions → Variables):

- `AZURE_RESOURCE_GROUP` — the resource group containing the Web App + ACR
- `AZURE_WEBAPP_NAME` — the App Service Web App name (Linux container web app)
- `ACR_NAME` — the Azure Container Registry resource name (not the login server)

### How to find values from your Bicep deployment outputs

If you deployed `infra/main.bicep` to a resource group, you can read outputs with Azure CLI:

```bash
# Replace with your RG and deployment name if different
RG="<your-resource-group-name>"
DEPLOYMENT_NAME="main"

az deployment group show --resource-group "$RG" --name "$DEPLOYMENT_NAME" --query properties.outputs.webAppName.value --output tsv
az deployment group show --resource-group "$RG" --name "$DEPLOYMENT_NAME" --query properties.outputs.acrName.value --output tsv
```

## Triggering the deployment

- Push to `main`, or
- Run the workflow manually via Actions → "Build and deploy container to App Service" → Run workflow
