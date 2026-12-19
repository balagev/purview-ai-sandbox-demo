using './main.bicep'

param prefix = 'aisbx'
param environment = 'demo'
param location = 'westeurope'
param deployPrivateEndpointScaffold = false
param tags = {
  workload: 'purview-ai-sandbox-demo'
  environment: 'demo'
  dataClassification: 'synthetic-demo-data-only'
  owner: 'security-demo'
}
