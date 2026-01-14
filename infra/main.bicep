// Main Bicep template for ZavaStorefront infrastructure
// This template orchestrates all Azure resources for the dev environment
targetScope = 'resourceGroup'

// Parameters
@description('The base name for all resources')
param baseName string = 'zavastore'

@description('The environment name (e.g., dev, staging, prod)')
param environment string = 'dev'

@description('The azd environment name (used for tagging resources for azd deploy discovery)')
param azdEnvName string = environment

@description('The Azure region for all resources')
param location string = 'westus3'

@description('The SKU for Azure Container Registry')
@allowed(['Basic', 'Standard', 'Premium'])
param acrSku string = 'Basic'

@description('The SKU for App Service Plan')
@allowed(['B1', 'B2', 'B3', 'S1', 'S2', 'S3'])
param appServicePlanSku string = 'B1'

@description('The Docker image name and tag')
param dockerImageName string = 'zavastorefront:latest'

@description('Tags to apply to all resources')
param tags object = {
  environment: environment
  application: 'zavaStorefront'
  managedBy: 'bicep'
  costCenter: 'engineering'
}

// Variables
var resourceGroupName = 'rg-${baseName}-${environment}-${location}'
var acrName = 'acr${baseName}${environment}${uniqueString(resourceGroup().id)}'
var appServicePlanName = 'asp-${baseName}-${environment}-${location}'
var webAppName = 'app-${baseName}-${environment}-${location}'
var appInsightsName = 'appi-${baseName}-${environment}-${location}'
var logAnalyticsName = 'log-${baseName}-${environment}-${location}'
var openAIName = 'oai-${baseName}-${environment}-${uniqueString(resourceGroup().id, baseName)}'

// Log Analytics Workspace (required for Application Insights)
resource logAnalytics 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: logAnalyticsName
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

// Module: Application Insights
module appInsights 'modules/appInsights.bicep' = {
  name: 'appInsightsDeployment'
  params: {
    name: appInsightsName
    location: location
    tags: tags
    workspaceResourceId: logAnalytics.id
  }
}

// Module: Azure Container Registry
module acr 'modules/acr.bicep' = {
  name: 'acrDeployment'
  params: {
    name: acrName
    location: location
    sku: acrSku
    tags: tags
  }
}

// Module: App Service Plan
module appServicePlan 'modules/appServicePlan.bicep' = {
  name: 'appServicePlanDeployment'
  params: {
    name: appServicePlanName
    location: location
    sku: appServicePlanSku
    tags: tags
  }
}

// Module: Web App for Containers
module webApp 'modules/webApp.bicep' = {
  name: 'webAppDeployment'
  params: {
    name: webAppName
    location: location
    appServicePlanId: appServicePlan.outputs.id
    acrLoginServer: acr.outputs.loginServer
    dockerImageName: dockerImageName
    appInsightsConnectionString: appInsights.outputs.connectionString
    appInsightsInstrumentationKey: appInsights.outputs.instrumentationKey
    tags: union(tags, {
      'azd-env-name': azdEnvName
      'azd-service-name': 'web'
    })
  }
}

// Module: Azure OpenAI Service (for GPT-4 and Phi access)
module openAI 'modules/foundry.bicep' = {
  name: 'openAIDeployment'
  params: {
    name: openAIName
    location: location
    tags: tags
  }
}

// Role Assignment: Grant AcrPull role to Web App's managed identity
resource acrPullRoleDefinition 'Microsoft.Authorization/roleDefinitions@2022-04-01' existing = {
  scope: subscription()
  name: '7f951dda-4ed3-4680-a7ca-43fe172d538d' // AcrPull role ID
}

// Reference the deployed ACR resource for role assignment
resource acrResource 'Microsoft.ContainerRegistry/registries@2023-11-01-preview' existing = {
  name: acrName
}

resource acrPullRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: acrResource
  name: guid(acrResource.id, webAppName, acrPullRoleDefinition.id)
  properties: {
    roleDefinitionId: acrPullRoleDefinition.id
    principalId: webApp.outputs.principalId
    principalType: 'ServicePrincipal'
  }
}

// Outputs
@description('The name of the resource group')
output resourceGroupName string = resourceGroupName

@description('The name of the Azure Container Registry')
output acrName string = acr.outputs.name

@description('The login server for the Azure Container Registry')
output acrLoginServer string = acr.outputs.loginServer

@description('The name of the App Service Plan')
output appServicePlanName string = appServicePlan.outputs.name

@description('The name of the Web App')
output webAppName string = webApp.outputs.name

@description('The default hostname of the Web App')
output webAppUrl string = webApp.outputs.defaultHostName

@description('The Application Insights instrumentation key')
@secure()
output appInsightsInstrumentationKey string = appInsights.outputs.instrumentationKey

@description('The Application Insights connection string')
@secure()
output appInsightsConnectionString string = appInsights.outputs.connectionString

@description('The name of the Azure OpenAI resource')
output openAIName string = openAI.outputs.name

@description('The endpoint of the Azure OpenAI resource')
output openAIEndpoint string = openAI.outputs.endpoint

@description('The principal ID of the Web App managed identity')
output webAppPrincipalId string = webApp.outputs.principalId

// Environment variables for azd hooks
@description('ACR name for azd environment')
output ACR_NAME string = acr.outputs.name

@description('Web App URL for azd environment')
output WEB_APP_URL string = webApp.outputs.defaultHostName
