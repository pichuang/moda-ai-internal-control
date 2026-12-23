targetScope = 'subscription'

@description('在本訂用帳戶指派非機敏 initiative。')
param assignNonSensitive bool = false

@description('在本訂用帳戶指派中度機敏 initiative。')
param assignModerateSensitive bool = false

@description('Log Analytics 工作區完整資源 ID。指派中度機敏 initiative 時必填。')
param logAnalyticsResourceId string = ''

@description('允許的資源區域；空清單會使受管資源顯示不合規。')
param allowedLocations array = []

@description('允許的模型發行者。')
param allowedPublishers array = []

@description('允許的模型資產 ID。')
param allowedAssetIds array = []

@description('允許的 Agent 出站目的地。')
param permittedDestinations array = []

var allowedSkusDefinition = loadJsonContent('../policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.json')
var disablePublicNetworkDefinition = loadJsonContent('../policyDefinitions/Foundry/Network/DisablePublicNetwork/azurepolicy.json')
var nonSensitivePolicySet = loadJsonContent('../policySetDefinitions/DataClassification/NonSensitive/azurepolicyset.json')
var moderatePolicySetTemplate = loadJsonContent('../policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json')
var nonSensitiveAssignmentTemplate = loadJsonContent('../policyAssignments/DataClassification/NonSensitive/azurepolicyassignment.json')
var moderateAssignmentTemplate = loadJsonContent('../policyAssignments/DataClassification/ModerateSensitive/azurepolicyassignment.json')
var moderatePolicySet = json(replace(replace(string(moderatePolicySetTemplate), '__ALLOWED_SKUS_POLICY_ID__', subscriptionResourceId('Microsoft.Authorization/policyDefinitions', 'foundry-allowed-deployment-skus')), '__DISABLE_PUBLIC_NETWORK_POLICY_ID__', subscriptionResourceId('Microsoft.Authorization/policyDefinitions', 'foundry-disable-public-network')))

resource allowedSkus 'Microsoft.Authorization/policyDefinitions@2021-06-01' = {
  name: 'foundry-allowed-deployment-skus'
  properties: allowedSkusDefinition.properties
}

resource disablePublicNetwork 'Microsoft.Authorization/policyDefinitions@2021-06-01' = {
  name: 'foundry-disable-public-network'
  properties: disablePublicNetworkDefinition.properties
}

resource nonSensitive 'Microsoft.Authorization/policySetDefinitions@2025-03-01' = {
  name: 'ai-nonsensitive'
  properties: nonSensitivePolicySet.properties
}

resource moderateSensitive 'Microsoft.Authorization/policySetDefinitions@2025-03-01' = {
  name: 'ai-moderate-sensitive'
  properties: moderatePolicySet.properties
}

resource nonSensitiveAssignment 'Microsoft.Authorization/policyAssignments@2023-04-01' = if (assignNonSensitive) {
  name: nonSensitiveAssignmentTemplate.name
  properties: union(nonSensitiveAssignmentTemplate.properties, {
    policyDefinitionId: nonSensitive.id
    scope: subscription().id
    parameters: {
      allowedPublishers: { value: allowedPublishers }
      allowedAssetIds: { value: allowedAssetIds }
    }
  })
}

resource moderateAssignment 'Microsoft.Authorization/policyAssignments@2023-04-01' = if (assignModerateSensitive) {
  name: moderateAssignmentTemplate.name
  properties: union(moderateAssignmentTemplate.properties, {
    policyDefinitionId: moderateSensitive.id
    scope: subscription().id
    parameters: {
      allowedPublishers: { value: allowedPublishers }
      allowedAssetIds: { value: allowedAssetIds }
      allowedLocations: { value: allowedLocations }
      logAnalyticsResourceId: { value: logAnalyticsResourceId }
      permittedDestinations: { value: permittedDestinations }
    }
  })
}
