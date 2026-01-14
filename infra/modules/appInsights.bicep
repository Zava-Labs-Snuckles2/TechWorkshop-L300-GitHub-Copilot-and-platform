// Application Insights module
@description('The name of the Application Insights resource')
param name string

@description('The location for the Application Insights resource')
param location string

@description('The resource ID of the Log Analytics workspace')
param workspaceResourceId string

@description('Tags to apply to the resource')
param tags object = {}

// Application Insights
resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: name
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: workspaceResourceId
    IngestionMode: 'LogAnalytics'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    DisableIpMasking: false
  }
}

// Outputs
@description('The resource ID of the Application Insights resource')
output id string = appInsights.id

@description('The name of the Application Insights resource')
output name string = appInsights.name

@description('The instrumentation key for Application Insights')
@secure()
output instrumentationKey string = appInsights.properties.InstrumentationKey

@description('The connection string for Application Insights')
@secure()
output connectionString string = appInsights.properties.ConnectionString

@description('The resource type of the Application Insights resource')
output resourceType string = appInsights.type
