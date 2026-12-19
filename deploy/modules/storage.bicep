param prefix string
param environment string
param location string
param tags object

@description('Optional user object ID that gets Storage Blob Data Contributor on the account.')
param dataContributorPrincipalId string = ''

var suffix = uniqueString(resourceGroup().id, prefix, environment, 'storage')
var normalizedPrefix = toLower(replace(prefix, '-', ''))
var storageAccountName = take('st${normalizedPrefix}${environment}${suffix}', 24)

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  tags: tags
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    publicNetworkAccess: 'Enabled'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
    }
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: 7
    }
    containerDeleteRetentionPolicy: {
      enabled: true
      days: 7
    }
  }
}

var containers = [
  'sandbox-docs'
  'rag-datasets'
  'fine-tune'
  'security-logs'
]

resource blobContainers 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = [for containerName in containers: {
  parent: blobService
  name: containerName
  properties: {
    publicAccess: 'None'
  }
}]

// Storage Blob Data Contributor for the demo operator, used by scripts/05-Upload-DemoFiles-To-AzureStorage.ps1
var storageBlobDataContributorRoleId = 'ba92f5b4-2d11-453d-a403-e96b0029c9fe'

resource blobContributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(dataContributorPrincipalId)) {
  scope: storage
  name: guid(storage.id, dataContributorPrincipalId, storageBlobDataContributorRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageBlobDataContributorRoleId)
    principalId: dataContributorPrincipalId
    principalType: 'User'
  }
}

output storageAccountName string = storage.name
output storageAccountId string = storage.id
