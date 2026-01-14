// Web App for Containers module
@description('The name of the Web App')
param name string

@description('The location for the Web App')
param location string

@description('The resource ID of the App Service Plan')
param appServicePlanId string

@description('The login server for the Azure Container Registry')
param acrLoginServer string

@description('The Docker image name and tag')
param dockerImageName string

@description('The Application Insights connection string')
@secure()
param appInsightsConnectionString string

@description('The Application Insights instrumentation key')
@secure()
param appInsightsInstrumentationKey string

@description('Tags to apply to the resource')
param tags object = {}

// Web App for Containers
resource webApp 'Microsoft.Web/sites@2023-12-01' = {
  name: name
  location: location
  tags: tags
  kind: 'app,linux,container'
  identity: {
    // System-assigned managed identity for ACR authentication
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlanId
    httpsOnly: true
    clientAffinityEnabled: false
    siteConfig: {
      // Linux app configuration
      linuxFxVersion: 'DOCKER|${acrLoginServer}/${dockerImageName}'
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      http20Enabled: true
      // Container registry configuration
      acrUseManagedIdentityCreds: true
      appSettings: [
        {
          name: 'WEBSITES_ENABLE_APP_SERVICE_STORAGE'
          value: 'false'
        }
        {
          name: 'DOCKER_REGISTRY_SERVER_URL'
          value: 'https://${acrLoginServer}'
        }
        {
          name: 'DOCKER_ENABLE_CI'
          value: 'true'
        }
        {
          name: 'APPLICATIONINSIGHTS_CONNECTION_STRING'
          value: appInsightsConnectionString
        }
        {
          name: 'ApplicationInsightsAgent_EXTENSION_VERSION'
          value: '~3'
        }
        {
          name: 'XDT_MicrosoftApplicationInsights_Mode'
          value: 'recommended'
        }
        {
          name: 'APPINSIGHTS_INSTRUMENTATIONKEY'
          value: appInsightsInstrumentationKey
        }
        {
          name: 'ASPNETCORE_ENVIRONMENT'
          value: 'Production'
        }
      ]
    }
  }
}

// Outputs
@description('The resource ID of the Web App')
output id string = webApp.id

@description('The name of the Web App')
output name string = webApp.name

@description('The default hostname of the Web App')
output defaultHostName string = webApp.properties.defaultHostName

@description('The principal ID of the Web App managed identity')
output principalId string = webApp.identity.principalId

@description('The resource type of the Web App')
output resourceType string = webApp.type
