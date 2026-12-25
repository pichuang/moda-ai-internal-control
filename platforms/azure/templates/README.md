# 參數說明與匯入範本

第一次使用請先看[操作指南](../user-guide.md)。這頁說明每個參數的意思、預設值和填法。

## 參數表

多數情況只要改一個開關；中度機敏再多填一個工作區資源 ID。

| 參數 | 白話說明 | 預設值 | 怎麼填 |
| --- | --- | --- | --- |
| `assignNonSensitive` | 開始檢查**低度機敏（非機敏）** | `false` | 要檢查就填 `true` |
| `assignModerateSensitive` | 開始檢查**中度機敏** | `false` | 要檢查就填 `true`，並填 `logAnalyticsResourceId` |
| `logAnalyticsResourceId` | 紀錄應該送到哪個 Log Analytics 工作區。只用於中度機敏 | 空白 | 工作區「屬性」裡的資源 ID，不是工作區 ID。填了不會自動幫你開啟紀錄 |
| `allowedLocations` | Azure 資源可以放在哪些區域。只用於中度機敏 | `taiwannorth`、`japaneast`、`japanwest` | [區域代碼][regions]，例如 `["japaneast"]` |
| `allowedPublishers` | 可以使用哪些廠商的模型 | `microsoft`、`openai`、`anthropic`，另含模型目錄的大小寫寫法 | 模型卡上的發行者名稱，例如 `["OpenAI"]`。大小寫要一致 |
| `allowedAssetIds` | 可以使用哪些特定模型 | 空清單 | 模型卡上的 Model ID，見[只核准特定模型](#只核准特定模型) |
| `permittedDestinations` | Agent 可以連到哪些外部網址。只用於中度機敏 | 空清單，代表都不核准 | `api.example.com` 或 `api.example.com/public/*`，不加 `https://`。最多 100 項。[填寫規則][egress] |

清單要用方括號和雙引號，例如 `["japaneast","japanwest"]`；空清單填 `[]`。

### 填錯會怎樣

這個範本只檢查、不阻擋，所以填錯不會讓服務停擺，但結果會不準：

- **漏填或拼錯**：原本核准的資源或模型會被列為不符合。
- **填太多**：不該放行的也會通過。
- **工作區填錯**：紀錄送對地方，仍會被列為不符合。

### 區域清單管不到什麼

`allowedLocations` 只看資源放在哪裡，不看模型在哪裡處理資料，也不檢查資源群組和沒有固定區域的 `global` 資源。[原則定義][locations]處理地點由部署類型決定，見[區域與模型怎麼選](../configuration.md#區域與模型怎麼選)。

### 發行者名稱的大小寫

微軟文件說明，這條原則的發行者名稱和模型 ID [區分大小寫][models-doc]；模型目錄的寫法是 `Microsoft`、`OpenAI`、`Anthropic`。預設清單因此同時列出目錄寫法和全小寫，共六個值：

```json
["Microsoft","OpenAI","Anthropic","microsoft","openai","anthropic"]
```

要移除某個廠商，兩種寫法都要刪。

### 只核准特定模型

模型只要符合發行者**或**模型 ID 其中一項就會通過，所以要先清空發行者清單：

```text
allowedPublishers = []
allowedAssetIds   = ["azureml://registries/azure-openai/models/gpt-5.2/versions/1"]
```

這樣只核准 `gpt-5.2` 的第 1 版。要核准所有版本，填到模型名稱並以 `/` 結尾，例如 `…/models/gpt-5.2/`；少了結尾的 `/`，名稱開頭相同的其他模型也會通過。兩份清單都空白時，所有模型都會被列為不符合。[填寫範例][models-doc]、[原則定義][models-rule]

## 完整清理

只想停止檢查，[刪除指派](../user-guide.md#停止檢查)就夠了。要連原則定義一起移除，先刪除所有相關指派，並確認沒有其他人在用這些定義，再依下列順序執行。`SUBSCRIPTION` 是訂用帳戶 ID。這不會移除 Foundry、模型或 Log Analytics 工作區。[原則組 CLI](https://learn.microsoft.com/en-us/cli/azure/policy/set-definition)、[原則定義 CLI](https://learn.microsoft.com/en-us/cli/azure/policy/definition)

```bash
az policy set-definition delete --subscription "$SUBSCRIPTION" --name 'ai-nonsensitive'
az policy set-definition delete --subscription "$SUBSCRIPTION" --name 'ai-moderate-sensitive'
az policy definition delete --subscription "$SUBSCRIPTION" --name 'foundry-allowed-deployment-skus'
az policy definition delete --subscription "$SUBSCRIPTION" --name 'foundry-disable-public-network'
```

## 重建範本

`azuredeploy.bicep` 從原則定義、原則組與指派的來源 JSON 讀取設定。執行 `python3 platforms/azure/tools/build.py` 會產生 CLI 匯入檔，並以 `az bicep build` 更新 `azuredeploy.json`；不要手改產生檔。

[regions]: https://learn.microsoft.com/en-us/azure/reliability/regions-list
[locations]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/General/AllowedLocations_Deny.json
[models-rule]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/Cognitive%20Services/AllowDeployRegistryModels_Audit.json
[models-doc]: https://learn.microsoft.com/en-us/azure/foundry/how-to/model-deployment-policy
[egress]: https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/govern-hosted-agent-egress-azure-policy#set-destination-and-action-requirements
