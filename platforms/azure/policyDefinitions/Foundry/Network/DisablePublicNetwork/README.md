# Foundry 停用公用網路存取

這個自訂原則檢查 Microsoft Foundry 帳戶是否停用公用網路存取。唯一的參數 `effect` 預設為 `Audit`（只報告）；可填 `Deny`（阻擋不合規的新建或更新）或 `Disabled`（不檢查），其他值不接受。切換至 `Deny` 前，先驗證私人連線可用。見[完整原則](azurepolicy.json)與 [Azure Policy 效果](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/effect-basics)。

## 檔案

- `azurepolicy.json` 是完整定義的唯一來源。
- `azurepolicy.rules.json` 與 `azurepolicy.parameters.json` 是由 `python3 platforms/azure/tools/build.py` 產生的 CLI 匯入檔，不要直接編輯。

## Azure Portal

在 Azure Policy 開啟 **Definitions**，選取 **+ Policy definition**，指定定義位置並選擇自訂定義。在編輯器將 `azurepolicy.json` 的 `properties.mode`、`properties.parameters` 與 `properties.policyRule` 填入對應欄位，再建立定義。指派時先選 Audit。

## Azure CLI

從儲存庫根目錄執行下列指令；先確認目標訂用帳戶與原則名稱。

```bash
az policy definition create \
  --subscription '<訂用帳戶>' \
  --name 'foundry-disable-public-network' \
  --display-name 'Foundry 停用公用網路存取' \
  --mode Indexed \
  --rules '@platforms/azure/policyDefinitions/Foundry/Network/DisablePublicNetwork/azurepolicy.rules.json' \
  --params '@platforms/azure/policyDefinitions/Foundry/Network/DisablePublicNetwork/azurepolicy.parameters.json'
```

使用範例範本時，兩個自訂原則會一併建立；請參考[訂用帳戶匯入說明](../../../../templates/README.md)。
