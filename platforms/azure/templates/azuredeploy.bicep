targetScope = 'subscription'

@description('在整個訂用帳戶啟用非機敏稽核。')
param assignNonSensitive bool = false

@description('在整個訂用帳戶啟用中度機敏稽核。')
param assignModerateSensitive bool = false

@description('Log Analytics 工作區完整資源 ID。指派中度機敏 initiative 時必填。')
param logAnalyticsResourceId string = ''

@description('允許的資源區域，只用於中度機敏稽核。此設定不限制模型處理地點。')
param allowedLocations array = [
  'taiwannorth'
  'japaneast'
  'japanwest'
]

@description('允許的模型發行者。名稱區分大小寫，預設同時列出模型目錄的寫法與全小寫。只想核准個別模型時，請清空此清單，改填模型資產 ID。')
param allowedPublishers array = [
  'Microsoft'
  'OpenAI'
  'Anthropic'
  'microsoft'
  'openai'
  'anthropic'
]

@description('允許的模型資產 ID。')
param allowedAssetIds array = []

@description('允許的 hosted agent 出站目的地，只用於中度機敏稽核。填主機名或主機名加路徑，不加通訊協定。')
param permittedDestinations array = []

var allowedSkusDefinition = loadJsonContent('../policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.json')
var disablePublicNetworkDefinition = loadJsonContent('../policyDefinitions/Foundry/Network/DisablePublicNetwork/azurepolicy.json')
var nonSensitivePolicySet = loadJsonContent('../policySetDefinitions/DataClassification/NonSensitive/azurepolicyset.json')
var moderatePolicySetTemplate = loadJsonContent('../policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json')
var nonSensitiveAssignmentTemplate = loadJsonContent('../policyAssignments/DataClassification/NonSensitive/azurepolicyassignment.json')
var moderateAssignmentTemplate = loadJsonContent('../policyAssignments/DataClassification/ModerateSensitive/azurepolicyassignment.json')
var moderatePolicySet = json(replace(replace(string(moderatePolicySetTemplate), '__ALLOWED_SKUS_POLICY_ID__', allowedSkus.id), '__DISABLE_PUBLIC_NETWORK_POLICY_ID__', disablePublicNetwork.id))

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
