targetScope = 'subscription'

@description('Log Analytics 工作區的完整資源 ID，供診斷原則使用。')
param logAnalyticsResourceId string

@description('允許的資源區域；空清單會使受管資源顯示不合規。')
param allowedLocations array = []

@description('允許的模型發行者。')
param allowedPublishers array = []

@description('允許的模型資產 ID。')
param allowedAssetIds array = []

@description('允許的 Agent 出站目的地。')
param permittedDestinations array = []

@description('在本訂用帳戶指派非機敏 initiative。')
param assignNonSensitive bool = false

@description('在本訂用帳戶指派中度機敏 initiative。')
param assignModerateSensitive bool = false

var builtinPrefix = '/providers/Microsoft.Authorization/policyDefinitions/'
var common = [
  {
    ref: 'disableKeys'
    id: '71ef260a-8f18-47b7-abcb-62d0673d94dc'
    version: '1.1.0'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'diagnosticLogs'
    id: '1b4d1c4e-934c-4703-944c-27c82c06bebb'
    version: '1.0.0'
    parameters: { effect: { value: 'AuditIfNotExists' } }
  }
  {
    ref: 'approvedModels'
    id: 'aafe3651-cb78-4f68-9f81-e7e41509110f'
    version: '1.0.2'
    parameters: {
      effect: { value: 'Audit' }
      allowedPublishers: { value: allowedPublishers }
      allowedAssetIds: { value: allowedAssetIds }
    }
  }
  {
    ref: 'modelEligibility'
    id: '8791d062-ba96-4c34-b604-8538f7e30ca0'
    version: '1.0.1'
    parameters: {
      effect: { value: 'Audit' }
      denyPreviewModels: { value: true }
    }
  }
]

var moderate = [
  {
    ref: 'modifyPublicNetwork'
    id: '47ba1dd7-28d9-4b07-a8d5-9813bed64e0c'
    version: '3.0.0'
    parameters: { effect: { value: 'Disabled' } }
  }
  {
    ref: 'privateLink'
    id: 'd6759c02-b87f-42b7-892e-71b3f471d782'
    version: '1.0.0'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'logsToWorkspace'
    id: '55d1f543-d1b0-4811-9663-d6d0dbc6326d'
    version: '1.1.0'
    parameters: {
      effect: { value: 'AuditIfNotExists' }
      logAnalytics: { value: logAnalyticsResourceId }
    }
  }
  {
    ref: 'cosmosDisableKeys'
    id: '5450f5bd-9c72-4390-a9c4-a7aba4edfdd2'
    version: '1.2.0'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'allowedLocations'
    id: 'e56962a6-4747-49cd-b67b-bf8b01975c4c'
    version: '1.1.0'
    parameters: {
      effect: { value: 'Audit' }
      listOfAllowedLocations: { value: allowedLocations }
    }
  }
  {
    ref: 'storagePublicNetwork'
    id: 'b2982f36-99f2-4db5-8eff-283140c09693'
    version: '1.1.0'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'storageSharedKey'
    id: '8c6a50c6-9ffd-4ae7-986f-5fa6111f9a54'
    version: '2.1.0'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'cosmosPublicNetwork'
    id: '797b37f7-06b8-444c-b1ad-fc62867f335a'
    version: '1.0.0'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'searchPublicNetwork'
    id: 'ee980b6d-0eca-4501-8d54-f6290fd512c3'
    version: '1.0.1'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'searchDisableKeys'
    id: '6300012e-e9a4-4649-b41f-a85f5c43be91'
    version: '1.0.1'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'vaultPurgeProtection'
    id: '0b60c0b2-2dc2-4e1c-b5c9-abbed971de53'
    version: '2.1.0'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'vaultPrivateLink'
    id: 'a6abeaec-4d90-4a02-805f-6b26c4d3fbe9'
    version: '1.2.1'
    parameters: { audit_effect: { value: 'Audit' } }
  }
  {
    ref: 'insightsPublicNetwork'
    id: '1bc02227-0cb6-4e11-8f53-eb0b22eab7e8'
    version: '1.1.0'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'insightsEntra'
    id: '199d5677-e4d9-4264-9465-efe1839c06bd'
    version: '1.0.0'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'approvedTools'
    id: 'e7352ad2-6c86-4a07-9573-47f67b557ba8'
    version: '1.0.0-preview'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'deniedTools'
    id: '7740c22b-07ef-4bac-9f5a-e38d188f80b7'
    version: '1.0.0-preview'
    parameters: { effect: { value: 'Audit' } }
  }
  {
    ref: 'hostedAgentEgress'
    id: 'd279dbb1-e60e-4ca0-8c2f-cc7a0f46166b'
    version: '1.0.0-preview'
    parameters: {
      effect: { value: 'Audit' }
      permittedDestinations: { value: permittedDestinations }
    }
  }
  {
    ref: 'raiEgress'
    id: '0cfd954d-079f-447f-91bf-89889e9d1de0'
    version: '1.0.1-preview'
    parameters: {
      effect: { value: 'Audit' }
      permittedDestinations: { value: permittedDestinations }
    }
  }
]

var commonReferences = [for p in common: {
  policyDefinitionReferenceId: p.ref
  policyDefinitionId: '${builtinPrefix}${p.id}'
  parameters: p.parameters
}]

var moderateReferences = [for p in concat(common, moderate): {
  policyDefinitionReferenceId: p.ref
  policyDefinitionId: '${builtinPrefix}${p.id}'
  parameters: p.parameters
}]

resource allowedSkus 'Microsoft.Authorization/policyDefinitions@2021-06-01' = {
  name: 'foundry-allowed-deployment-skus'
  properties: {
    displayName: 'Foundry 模型部署 SKU 允許清單'
    policyType: 'Custom'
    mode: 'All'
    parameters: loadJsonContent('./policies/allowed-deployment-skus.params.json')
    policyRule: loadJsonContent('./policies/allowed-deployment-skus.rules.json')
  }
}

resource disablePublicNetwork 'Microsoft.Authorization/policyDefinitions@2021-06-01' = {
  name: 'foundry-disable-public-network'
  properties: {
    displayName: 'Foundry 停用公用網路存取'
    policyType: 'Custom'
    mode: 'Indexed'
    parameters: loadJsonContent('./policies/disable-public-network.params.json')
    policyRule: loadJsonContent('./policies/disable-public-network.rules.json')
  }
}

resource nonSensitive 'Microsoft.Authorization/policySetDefinitions@2025-03-01' = {
  name: 'ai-nonsensitive'
  properties: {
    displayName: '人工智慧內控：非機敏'
    policyType: 'Custom'
    policyDefinitions: commonReferences
  }
}

resource moderateSensitive 'Microsoft.Authorization/policySetDefinitions@2025-03-01' = {
  name: 'ai-moderate-sensitive'
  properties: {
    displayName: '人工智慧內控：中度機敏'
    policyType: 'Custom'
    policyDefinitions: concat(
      moderateReferences,
      [
        {
          policyDefinitionReferenceId: 'allowedDeploymentSkus'
          policyDefinitionId: allowedSkus.id
          parameters: { effect: { value: 'Audit' } }
        }
        {
          policyDefinitionReferenceId: 'disablePublicNetwork'
          policyDefinitionId: disablePublicNetwork.id
          parameters: { effect: { value: 'Audit' } }
        }
      ]
    )
  }
}

resource nonSensitiveAssignment 'Microsoft.Authorization/policyAssignments@2023-04-01' = if (assignNonSensitive) {
  name: 'ai-nonsensitive'
  properties: {
    displayName: '人工智慧內控：非機敏'
    policyDefinitionId: nonSensitive.id
    enforcementMode: 'Default'
  }
}

resource moderateAssignment 'Microsoft.Authorization/policyAssignments@2023-04-01' = if (assignModerateSensitive) {
  name: 'ai-moderate-sensitive'
  properties: {
    displayName: '人工智慧內控：中度機敏'
    policyDefinitionId: moderateSensitive.id
    enforcementMode: 'Default'
  }
}
