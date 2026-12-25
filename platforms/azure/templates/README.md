# 訂用帳戶匯入範本

要部署時，先按[低度或中度機敏操作指南](../user-guide.md)選一條路徑，再查下表。預設只建立原則定義與原則組，不指派也不檢查資源。

## 參數表

下表列的是 [Bicep 範本](azuredeploy.bicep)的全部 7 個參數。清單請使用 JSON 陣列，例如 `["japaneast"]`；空清單請填 `[]`，不要填空字串 `""`。兩個指派開關皆可填 `true` 或 `false`，通常只開啟與資料分級相符的一個。[ARM 範本參數](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/parameters)

| 參數 | 用在哪裡，預設是什麼？ | 可以填什麼？填錯會怎樣？ |
| --- | --- | --- |
| `assignNonSensitive` | 非機敏。預設 `false`，只匯入，不開始檢查。 | `true` 開始稽核整個訂用帳戶。若漏開，不會建立非機敏指派；若在錯的訂用帳戶開啟，就會檢查錯的範圍。 |
| `assignModerateSensitive` | 中度機敏。預設 `false`，只匯入，不開始檢查。 | `true` 開始稽核整個訂用帳戶，須提供工作區 ID。若與另一個開關同時為 `true`，兩組會重疊檢查，不會分流。 |
| `logAnalyticsResourceId` | 只用於中度機敏，確認稽核日誌送到哪一個工作區。範本預設 `""`；**指派時必填**。 | 填既有 Log Analytics 工作區的完整資源 ID：`/subscriptions/<訂用帳戶>/resourceGroups/<資源群組>/providers/Microsoft.OperationalInsights/workspaces/<工作區>`。不是工作區 GUID 或金鑰。留空或格式錯誤可能導致指派失敗；指到另一個工作區時，原則會拿錯的目的地判斷，不會幫你更改日誌設定。[工作區原則原始定義](https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/Monitoring/DS_LA_cognitiveservices-accounts_DINE.json)、[Azure CLI 工作區查詢](https://learn.microsoft.com/en-us/cli/azure/monitor/log-analytics/workspace#az-monitor-log-analytics-workspace-show) |
| `allowedLocations` | 只用於中度機敏。預設 `["taiwannorth","japaneast","japanwest"]`，檢查 Azure **資源**放的位置。 | 填核准的 [Azure 地區代碼](https://learn.microsoft.com/en-us/azure/reliability/regions-list)。少填、拼錯或填 `[]`，會讓應涵蓋的區域型資源被標為不合規；多填會放寬檢查。這條[區域定義][locations]不檢查 `global` 資源、資源群組或模型實際處理地點。 |
| `allowedPublishers` | 兩級都用。預設 `["microsoft","openai","anthropic"]`。一個發行者命中，該發行者的模型就通過這條檢查。 | 從模型卡核對 Publisher，Microsoft Learn 的例子是 `Microsoft`（model router）、`OpenAI`（GPT）及 `Anthropic`（Claude）。填錯名稱會失去該項命中，多填會放寬到更多模型。只核准個別模型，就填 `[]` 並設定 `allowedAssetIds`。見下方[大小寫說明](#怎麼核對模型值)。 |
| `allowedAssetIds` | 兩級都用。預設 `[]`，不用個別模型補充放行。 | 從模型卡複製 Model ID，例如 `azureml://registries/azure-openai/models/gpt-5.2/versions/1`。填太短可能連同其他模型一起命中；填錯就不會命中該值。發行者與資產 ID **任一命中**即可，兩個清單都空才會使受此原則評估的模型都不合規。[原始定義][models-rule]、[填寫範例][models-doc] |
| `permittedDestinations` | 只用於中度機敏。預設 `[]`，不核准出站規則放行任何目的地。 | 填 `api.example.com`（整個主機）或 `api.example.com/public/*`（限定路徑），不要帶 `https://`、連接埠、查詢字串或井號；上限 100 項。寫太廣會放寬檢查；填錯或留空時，對應放行規則可能報不合規。這只檢查 hosted agent 與其網路防護設定，不會建立或執行防火牆規則。[出站值格式][egress] |

這兩組原則的效果固定為 [Audit 或 AuditIfNotExists](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/effect-basics)，不是參數；使用者收到的是設定檢查結果。中度機敏另有 Agent 工具規則：空的核准清單會標記有工具的 Agent，空的禁止清單沒有禁止項目。需要調整時，請由維護者改[原則組定義](../policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json)，不是填在出站清單。

### 怎麼核對模型值

核准模型的[公開定義][models-rule]比對的是 `model.publisher` 欄位，不是模型名、登錄檔名稱或 Marketplace 方案 ID。它用 `notin` 比對發行者，用 `contains` 比對資產 ID。[Azure Policy 通用規則文件](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/definition-structure-policy-rule#conditions)說明一般字串條件不分大小寫，但 [Foundry 模型專用指引][models-doc]要求依模型卡的大小寫填寫。預設保留小寫；實際指派請先核對結果，若模型不符預期，改填模型卡顯示的完整名稱（例如 [Anthropic][anthropic]）。選用個別模型時，優先複製含版本的完整 ID；不要只填模型名或大範圍 ID。

## 完整清理

只有停止檢查時，移除指派就夠了。若要移除本次新增的全部原則，先依[回復步驟](../user-guide.md#回復)移除有建立的指派（包括自行指派的較小範圍）。確認沒有其他指派引用這兩組原則、也沒有其他原則組引用這兩個定義，而且確定不是部署前就存在的資源，才按下列順序移除。這不會移除 Foundry 帳戶、模型或日誌工作區。[原則組 CLI](https://learn.microsoft.com/en-us/cli/azure/policy/set-definition)、[原則定義 CLI](https://learn.microsoft.com/en-us/cli/azure/policy/definition)

```bash
az policy set-definition delete --subscription "$SUBSCRIPTION" --name 'ai-nonsensitive'
az policy set-definition delete --subscription "$SUBSCRIPTION" --name 'ai-moderate-sensitive'
az policy definition delete --subscription "$SUBSCRIPTION" --name 'foundry-allowed-deployment-skus'
az policy definition delete --subscription "$SUBSCRIPTION" --name 'foundry-disable-public-network'
```

## 重建範本

`azuredeploy.bicep` 從原則定義、原則組與指派的來源 JSON 讀取設定。執行 `python3 platforms/azure/tools/build.py` 會產生 CLI 匯入檔，並以 `az bicep build` 更新 `azuredeploy.json`；不要手改產生檔。

[locations]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/General/AllowedLocations_Deny.json
[models-rule]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/Cognitive%20Services/AllowDeployRegistryModels_Audit.json
[models-doc]: https://learn.microsoft.com/en-us/azure/foundry/how-to/model-deployment-policy
[anthropic]: https://ai.azure.com/catalog/publishers/anthropic
[egress]: https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/govern-hosted-agent-egress-azure-policy#set-destination-and-action-requirements
