# 參數說明與匯入範本

第一次使用請先看[操作指南](../user-guide.md)。這頁說明每個參數的意思、預設值和填法。

## 參數表

多數情況只要改一個開關；中度機敏再多填一個工作區資源 ID。

| 參數 | 白話說明 | 預設值 | 怎麼填 |
| --- | --- | --- | --- |
| `assignNonSensitive` | 開始檢查**非機敏** | `false` | 要檢查就填 `true` |
| `assignModerateSensitive` | 開始檢查**中度機敏** | `false` | 要檢查就填 `true`，並填 `logAnalyticsResourceId` |
| `logAnalyticsResourceId` | 紀錄應該送到哪個 Log Analytics 工作區。只用於中度機敏 | 空白 | 工作區「屬性」裡的資源 ID，不是工作區 ID。填了不會自動幫你開啟紀錄 |
| `allowedLocations` | 兩級都用這份清單檢查資源位置，只列出不符合的資源，不阻擋部署 | `["japaneast"]`（日本東部） | 保留預設，或填入機關核准的[區域代碼][regions] |
| `allowedPublishers` | 哪些廠商的模型會通過核准模型檢查 | `Microsoft`、`OpenAI`、`microsoft`、`openai` | 模型卡上的發行者名稱，例如 `["OpenAI"]`。大小寫要一致 |
| `allowedAssetIds` | 可以使用哪些特定模型 | 空清單 | 模型卡上的 Model ID，見[只核准特定模型](#只核准特定模型) |
| `permittedDestinations` | 檢查 hosted agent 設定允許哪些對外目的地。只用於中度機敏，不會替 Agent 設定連線限制 | 空清單，代表沒有核准任何目的地 | `api.example.com` 或 `api.example.com/public/*`，不加 `https://`、連接埠、查詢字串或片段。只填主機名稱會涵蓋所有路徑。最多 100 項。[填寫規則][egress] |

清單要用方括號和雙引號，例如 `["japaneast"]`；空清單填 `[]`。

### 填錯會怎樣

這個範本只檢查、不阻擋，所以填錯不會讓服務停擺，但結果會不準：

- **漏填或拼錯**：原本核准的資源或模型會被列為不符合。
- **填太多**：不該放行的也會通過。
- **工作區填錯**：紀錄送對地方，仍會被列為不符合。

### 區域清單管不到什麼

依[原則定義][locations]，`allowedLocations` 只看資源放在哪裡，不看模型在哪裡處理資料，也不涵蓋資源群組、`global` 資源和 Azure AD B2C 目錄。模型的處理地點另見[區域與模型怎麼選](../configuration.md#區域與模型怎麼選)。

### 發行者名稱的大小寫

依[微軟文件][models-doc]，設定時請照模型卡上的發行者名稱或模型 ID 填寫，包含大小寫。兩級預設都包含模型卡上的 [`Microsoft`][microsoft-model]、[`OpenAI`][openai-model] 及其全小寫寫法，共四個值：

```json
["Microsoft","OpenAI","microsoft","openai"]
```

要移除某個廠商，兩種寫法都要刪。預設不含 Anthropic，因為 [Claude](../configuration.md#claude) 未在日本東部提供，部署類型也不符合中度機敏預設檢查。

### 只核准特定模型

模型只要符合發行者**或**模型 ID 其中一項就會通過，所以要先清空發行者清單：

```text
allowedPublishers = []
allowedAssetIds   = ["azureml://registries/azure-openai/models/gpt-5.2/versions/1"]
```

上例是微軟文件的填法：核准指定版本時，複製含版本的完整 Model ID。要核准某模型的所有版本，填到模型名稱並以 `/` 結尾，例如 `…/models/gpt-5.2/`；少了結尾的 `/`，名稱開頭相同的其他模型也會通過。兩份清單都空白時，受此原則評估的模型都會被列為不符合。[填寫範例][models-doc]、[原則定義][models-rule]

## 完整清理

只想停止檢查，[刪除指派](../user-guide.md#停止檢查)就夠了。要連原則定義一起移除，先刪除所有相關指派，並確認沒有其他人在用這些定義，再依下列順序執行。`SUBSCRIPTION` 是訂用帳戶 ID。這不會移除 Foundry、模型或 Log Analytics 工作區。[原則組 CLI](https://learn.microsoft.com/en-us/cli/azure/policy/set-definition)、[原則定義 CLI](https://learn.microsoft.com/en-us/cli/azure/policy/definition)

下列指令使用原則組定義的名稱，和以 `moda-` 開頭的指派名稱不同。

```bash
az policy set-definition delete --subscription "$SUBSCRIPTION" --name 'ai-nonsensitive'
az policy set-definition delete --subscription "$SUBSCRIPTION" --name 'ai-moderate-sensitive'
az policy definition delete --subscription "$SUBSCRIPTION" --name 'foundry-allowed-deployment-skus'
az policy definition delete --subscription "$SUBSCRIPTION" --name 'foundry-disable-public-network'
```

## 重建範本

`azuredeploy.bicep` 從原則定義、原則組與指派的來源 JSON 讀取設定。執行 `python3 platforms/azure/tools/build.py` 會產生 CLI 匯入檔，並以 `az bicep build` 更新 `azuredeploy.json`；不要手改產生檔。

這份範本以訂用帳戶為範圍，指派名稱 `moda-ai-nonsensitive`（20 字元）與 `moda-ai-moderate-sensitive`（26 字元）都符合 64 字元上限。若自行改成管理群組範圍，指派名稱上限為 24 字元，中度機敏可改用 `moda-ai-moderate-sens`。[Azure 資源命名規則][naming-rules]

[regions]: https://learn.microsoft.com/en-us/azure/reliability/regions-list
[locations]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/General/AllowedLocations_Deny.json
[models-rule]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/Cognitive%20Services/AllowDeployRegistryModels_Audit.json
[models-doc]: https://learn.microsoft.com/en-us/azure/foundry/how-to/model-deployment-policy
[microsoft-model]: https://ai.azure.com/catalog/models/Phi-4
[openai-model]: https://ai.azure.com/catalog/models/gpt-4.1-mini
[egress]: https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/govern-hosted-agent-egress-azure-policy#set-destination-and-action-requirements
[naming-rules]: https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/resource-name-rules#microsoftauthorization
