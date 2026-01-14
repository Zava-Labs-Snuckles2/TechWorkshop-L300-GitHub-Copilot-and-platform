// Azure Container Registry module
@description('The name of the Azure Container Registry')
param name string

@description('The location for the Azure Container Registry')
param location string

@description('The SKU for the Azure Container Registry')
@allowed(['Basic', 'Standard', 'Premium'])
param sku string = 'Basic'

@description('Tags to apply to the resource')
param tags object = {}

// Azure Container Registry
resource containerRegistry 'Microsoft.ContainerRegistry/registries@2023-11-01-preview' = {
  name: name
  location: location
  tags: tags
  sku: {
    name: sku
  }
  properties: {
    // Enable admin user is disabled for security - using managed identity instead
    adminUserEnabled: false
    // Anonymous pull is disabled per security best practices
    anonymousPullEnabled: false
    // Data endpoint is not supported on Basic SKU
    dataEndpointEnabled: sku != 'Basic'
    // Public network access is enabled for development
    publicNetworkAccess: 'Enabled'
    // Network rule bypass for Azure services
    networkRuleBypassOptions: 'AzureServices'
    policies: {
      // Quarantine policy for scanning images (Premium SKU only)
      quarantinePolicy: {
        status: 'disabled'
      }
      // Trust policy for content trust (Premium SKU only)
      trustPolicy: {
        type: 'Notary'
        status: 'disabled'
      }
      // Retention policy for untagged manifests (Premium SKU only)
      retentionPolicy: {
        days: 7
        status: 'disabled'
      }
      // Export policy
      exportPolicy: {
        status: 'enabled'
      }
    }
    encryption: {
      status: 'disabled'
    }
  }
}

// Outputs
@description('The resource ID of the Azure Container Registry')
output id string = containerRegistry.id

@description('The name of the Azure Container Registry')
output name string = containerRegistry.name

@description('The login server URL for the Azure Container Registry')
output loginServer string = containerRegistry.properties.loginServer

@description('The resource type of the Azure Container Registry')
output resourceType string = containerRegistry.type
