// Azure OpenAI Service module for GPT-4 and Phi model access
@description('The name of the Azure OpenAI resource')
param name string

@description('The location for the Azure OpenAI resource')
param location string

@description('Tags to apply to the resource')
param tags object = {}

@description('The SKU for Azure OpenAI Service')
param sku string = 'S0'

// Azure OpenAI Service
resource openAI 'Microsoft.CognitiveServices/accounts@2023-10-01-preview' = {
  name: name
  location: location
  tags: tags
  kind: 'OpenAI'
  sku: {
    name: sku
  }
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    customSubDomainName: name
    publicNetworkAccess: 'Enabled'
    networkAcls: {
      defaultAction: 'Allow'
    }
    disableLocalAuth: false
  }
}

// GPT-4o Model Deployment
resource gpt4oDeployment 'Microsoft.CognitiveServices/accounts/deployments@2023-10-01-preview' = {
  parent: openAI
  name: 'gpt-4o'
  sku: {
    name: 'Standard'
    capacity: 10
  }
  properties: {
    model: {
      format: 'OpenAI'
      name: 'gpt-4o'
      version: '2024-05-13'
    }
    raiPolicyName: 'Microsoft.Default'
  }
}

// Outputs
@description('The resource ID of the Azure OpenAI account')
output id string = openAI.id

@description('The name of the Azure OpenAI account')
output name string = openAI.name

@description('The principal ID of the Azure OpenAI managed identity')
output principalId string = openAI.identity.principalId

@description('The resource type of the Azure OpenAI account')
output resourceType string = openAI.type

@description('The endpoint URL for the Azure OpenAI account')
output endpoint string = openAI.properties.endpoint

@description('The GPT-4o deployment name')
output gpt4oDeploymentName string = gpt4oDeployment.name
