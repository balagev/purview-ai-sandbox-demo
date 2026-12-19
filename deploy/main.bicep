targetScope = 'resourceGroup'

@description('Short alphanumeric workload prefix. Use lowercase letters and numbers only for globally unique resource names.')
@minLength(3)
@maxLength(10)
param prefix string = 'aisbx'

@description('Environment name used in resource tags and names.')
@allowed([
  'demo'
  'dev'
  'test'
])
param environment string = 'demo'

@description('Azure region for all resources.')
param location string = resourceGroup().location

@description('Deploy an optional VNet and private endpoint scaffold for Storage and Key Vault. Leave false for a simple demo.')
param deployPrivateEndpointScaffold bool = false

@description('Optional Entra object ID of the user who runs the demo scripts. When set, it gets Storage Blob Data Contributor and Key Vault Secrets Officer so that scripts 05 and 07 can write data.')
param deployerPrincipalId string = ''

@description('Tags applied to all resources.')
param tags object = {
  workload: 'purview-ai-sandbox-demo'
  environment: environment
  dataClassification: 'synthetic-demo-data-only'
  owner: 'security-demo'
}

var suffix = uniqueString(resourceGroup().id, prefix, environment)
var namePrefix = '${prefix}-${environment}'

module storage './modules/storage.bicep' = {
  name: 'storage-${suffix}'
  params: {
    prefix: prefix
    environment: environment
    location: location
    tags: tags
    dataContributorPrincipalId: deployerPrincipalId
  }
}

module keyVault './modules/keyvault.bicep' = {
  name: 'keyvault-${suffix}'
  params: {
    prefix: prefix
    environment: environment
    location: location
    tags: tags
    operatorPrincipalId: deployerPrincipalId
  }
}

module logAnalytics './modules/loganalytics.bicep' = {
  name: 'loganalytics-${suffix}'
  params: {
    namePrefix: namePrefix
    location: location
    tags: tags
  }
}

module privateEndpoints './modules/network-private-endpoints.bicep' = if (deployPrivateEndpointScaffold) {
  name: 'network-pe-${suffix}'
  params: {
    namePrefix: namePrefix
    location: location
    tags: tags
    storageAccountId: storage.outputs.storageAccountId
    keyVaultId: keyVault.outputs.keyVaultId
  }
}

output storageAccountName string = storage.outputs.storageAccountName
output storageAccountId string = storage.outputs.storageAccountId
output keyVaultName string = keyVault.outputs.keyVaultName
output keyVaultId string = keyVault.outputs.keyVaultId
output logAnalyticsWorkspaceName string = logAnalytics.outputs.workspaceName
output logAnalyticsWorkspaceId string = logAnalytics.outputs.workspaceId
output privateEndpointVnetName string = deployPrivateEndpointScaffold ? privateEndpoints!.outputs.vnetName : ''
