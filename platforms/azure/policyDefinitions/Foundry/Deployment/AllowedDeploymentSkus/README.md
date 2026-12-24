# Foundry 模型部署 SKU 允許清單

這個自訂原則稽核不在 `allowedSkus` 清單中的模型部署 SKU。租用戶實測中，限制部署 SKU 的原則擋下 GlobalStandard 部署，但沒有部署的模型仍可透過 instant access 呼叫；此結果只適用於所測 SKU 原則，不能代表其他 Azure Policy 的行為。實測定義與本 repo JSON 是否相同未知，本 repo 定義、initiative 與匯入範本仍未在租用戶部署驗證。詳見[租用戶實測結果](../../../../lab-results.md)。預設效果為 Audit；將效果改為 Deny 前，先在測試範圍確認別名與允許清單。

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
