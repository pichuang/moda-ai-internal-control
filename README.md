# 人工智慧應用內控參考

整理數位發展部《人工智慧應用內控管理要點（範本）》的重點，並提供平台設定與政策實作參考。機關應依自身業務、資料分級、契約及風險評估決定適用措施；套用設定不代表符合內控要求。

**查證日：2026-12-23。**本專案非官方、未經法律審查、未在任何租用戶實測。原始分析曾經另一個 AI 模型審核，本次公開整理尚未經獨立複審。產品功能與文件可能變動，使用前應重新確認。

## 目錄

- [範本分析](docs/template-analysis.md)：適用對象、資料分級、環境與治理要求。
- [平台設定清單](platforms/azure/configuration.md)：依資料等級規劃設定與尚待驗證事項。
- [平台原則策略與自訂原則](platforms/azure/policy.md)：內建原則、限制、JSON 與建立指令。

## 一次匯入原則

訂用帳戶層級範本會建立 2 個自訂原則及非機敏、中度機敏 2 個 initiative，預設**不指派**。範本已編譯，但未在任何租用戶驗證或實測；應先在測試範圍確認相依、版本與效果。

[![部署至 Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Fpichuang%2Fmoda-ai-internal-control%2Fai-internal-control%2Fplatforms%2Fazure%2Fazuredeploy.json)

按鈕目前指向提案分支；若該分支移除，請改用主分支的範本。部署需要訂用帳戶層級的原則定義、initiative、指派及部署寫入權限；先確認目標名稱沒有既有同名定義或指派，避免覆寫。

不論是否指派，都必須輸入 Log Analytics 工作區完整資源 ID，供中度機敏診斷原則使用。`allowedLocations`、`allowedPublishers`、`allowedAssetIds` 及 `permittedDestinations` 預設空陣列：空的模型清單會使所有模型不合規；空區域清單會使受管資源不合規；出站清單也需依實際需求填寫。

`assignNonSensitive` 與 `assignModerateSensitive` 預設為 `false`；設為 `true` 才會在**整個訂用帳戶**指派相應 initiative，兩者同時啟用會同時套用。需要依資料分級隔離時，請另行設計較窄範圍，不要假設兩個指派會自動區分資源。原則效果固定為 Audit 或 AuditIfNotExists，`47ba1dd7` 固定為 Disabled，不建立 remediation 或角色指派；變更效果前應評估影響並重新設定。

### Azure Portal

1. 選取上方按鈕，確認載入的範本與來源。
2. 或在 Portal 搜尋「部署自訂範本」，選取「在編輯器中建立您自己的範本」，載入本專案的 [azuredeploy.json](platforms/azure/azuredeploy.json) 並儲存。
3. 選擇目標訂用帳戶與部署位置，填入工作區資源 ID 及清單；只有明確需要指派時才將相應參數設為 `true`。
4. 檢查範本及參數，取得授權後部署。完成後在 Azure Policy 確認定義、initiative 及是否有預期的指派。

### Azure CLI

從儲存庫根目錄執行；替換尖括號內的值。`--location` 是部署紀錄的位置，並非模型處理地點。以下先預覽，再經授權後建立；不執行任何指派。

```bash
az deployment sub what-if \
  --subscription '<訂用帳戶>' \
  --location '<部署位置>' \
  --template-file platforms/azure/azuredeploy.json \
  --parameters 'logAnalyticsResourceId=<工作區完整資源 ID>'

az deployment sub create \
  --subscription '<訂用帳戶>' \
  --location '<部署位置>' \
  --template-file platforms/azure/azuredeploy.json \
  --parameters 'logAnalyticsResourceId=<工作區完整資源 ID>'
```

確定需要指派時，在 `--parameters` 後另提供 `assignNonSensitive=true` 或 `assignModerateSensitive=true`，並提供適用的允許清單。先在測試範圍核對政策結果與影響。

### 清理

下列指令會移除訂用帳戶層級的指派與定義。**先確認名稱、範圍、其他引用及刪除授權**；未建立的指派不需執行相應指令。順序為先指派、再 initiative、最後自訂原則：

```bash
az policy assignment delete --subscription '<訂用帳戶>' --name 'ai-nonsensitive'
az policy assignment delete --subscription '<訂用帳戶>' --name 'ai-moderate-sensitive'
az policy set-definition delete --subscription '<訂用帳戶>' --name 'ai-nonsensitive'
az policy set-definition delete --subscription '<訂用帳戶>' --name 'ai-moderate-sensitive'
az policy definition delete --subscription '<訂用帳戶>' --name 'foundry-allowed-deployment-skus'
az policy definition delete --subscription '<訂用帳戶>' --name 'foundry-disable-public-network'
```

參考：[訂用帳戶部署](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deploy-to-subscription)、[原則指派 CLI](https://learn.microsoft.com/en-us/cli/azure/policy/assignment)、[initiative CLI](https://learn.microsoft.com/en-us/cli/azure/policy/set-definition)、[原則定義 CLI](https://learn.microsoft.com/en-us/cli/azure/policy/definition)。
