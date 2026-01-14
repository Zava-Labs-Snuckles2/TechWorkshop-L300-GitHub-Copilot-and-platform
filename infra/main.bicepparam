using 'main.bicep'

// Environment configuration
param baseName = 'zavastore'
param environment = 'dev'
param azdEnvName = 'TechWorkshopGitHubCopilotPlatform2'
param location = 'swedencentral'  // Change to your preferred region

// SKU configuration (dev-appropriate sizes)
param acrSku = 'Basic'
param appServicePlanSku = 'S1'

// Docker image configuration
param dockerImageName = 'zavastorefront:latest'

// Tags
param tags = {
  environment: 'dev'
  application: 'ZavaStorefront'
  managedBy: 'bicep'
  costCenter: 'engineering'
}
