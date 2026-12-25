# Foundry 模型部署 SKU 允許清單

這個自訂原則檢查模型的部署類型，不檢查模型名稱或實際處理地點。個別測試中，限制部署類型擋下 GlobalStandard 部署，卻沒有擋下透過 instant access 的模型呼叫。見[測試紀錄](../../../../lab-results.md)。

| 參數 | 預設與填法 |
| --- | --- |
| `allowedSkus` | 預設 `["Standard","ProvisionedManaged"]`。按獲准的處理地點填[部署類型代碼](https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types)。打錯或漏填會標記原本獲准的部署；填得太廣會放寬檢查。 |
| `effect` | 預設 `Audit`（只報告）。可填 `Deny`（阻擋不合規的新建或更新）或 `Disabled`（不檢查）；其他值不接受。切換至 `Deny` 前，先在測試範圍核對影響。 |

預設值見[完整原則](azurepolicy.json)，效果見 [Azure Policy 文件](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/effect-basics)。

## 檔案

- `azurepolicy.json` 是完整定義的唯一來源。
- `azurepolicy.rules.json` 與 `azurepolicy.parameters.json` 是由 `python3 platforms/azure/tools/build.py` 產生的 CLI 匯入檔，不要直接編輯。

## Azure Portal

在 Azure Policy 開啟 **Definitions**，選取 **+ Policy definition**，指定定義位置並選擇自訂定義。在編輯器將 `azurepolicy.json` 的 `properties.mode`、`properties.parameters` 與 `properties.policyRule` 填入對應欄位，再建立定義。以 Portal 指派原則時先選 Audit，核對允許的 SKU。

## Azure CLI

從儲存庫根目錄執行下列指令；先確認目標訂用帳戶與原則名稱。

```bash
az policy definition create \
  --subscription '<訂用帳戶>' \
  --name 'foundry-allowed-deployment-skus' \
  --display-name 'Foundry 模型部署 SKU 允許清單' \
  --mode All \
  --rules '@platforms/azure/policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.rules.json' \
  --params '@platforms/azure/policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.parameters.json'
```

使用範例範本時，兩個自訂原則會一併建立；請參考[訂用帳戶匯入說明](../../../../templates/README.md)。
