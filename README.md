# 人工智慧應用內控參考

整理數位發展部《人工智慧應用內控管理要點（範本）》的重點，並提供平台設定與政策實作參考。機關應依自身業務、資料分級、契約及風險評估決定適用措施；套用設定不代表符合內控要求。

**查證日：2026-12-25。**本專案非官方、未經法律審查。已在租用戶測試個別原則行為，但不是本 repo 的一次匯入範本、initiative 或指派；實測定義與本 repo JSON 是否相同未知，這些檔案仍未在租用戶部署或驗證。產品功能與文件可能變動，使用前應重新確認。

## 目錄

- [範本分析](docs/template-analysis.md)：適用對象、資料分級、環境與治理要求。
- [平台設定清單](platforms/azure/configuration.md)：依資料等級規劃設定與尚待驗證事項。
- [平台原則策略與自訂原則](platforms/azure/policy.md)：內建原則、限制、JSON 與建立指令。
- [租用戶實測結果](platforms/azure/lab-results.md)：個別原則行為、測試條件、限制與未解問題。
- [維護與延伸指南](AGENTS.md)：fork 後需調整項目、來源檔與驗證方式。

## 目錄結構

Azure 內容放在 `platforms/azure/`，參考 Azure/azure-policy 的分層目錄慣例：

- `policyDefinitions/`：每個自訂原則各有一個資料夾，含完整定義、CLI 匯入用 rules／parameters JSON 與 Portal／CLI 說明。
- `policySetDefinitions/`：以 `azurepolicyset.json` 定義非機敏與中度機敏 initiative；內建原則只引用原則 ID。
- `policyAssignments/`：分資料類別保存 opt-in assignment 定義。
- `templates/`：訂用帳戶層級 Bicep 與編譯後的 `azuredeploy.json`。
- `tools/`：從完整自訂原則定義產生 CLI 匯入 JSON，並編譯 Bicep 範本。
- `configuration.md`、`policy.md`：平台設定及原則說明。
- `lab-results.md`：個別原則行為的租用戶實測結果與尚未解答的問題。

## 一次匯入原則

訂用帳戶層級範本會建立 2 個自訂原則、2 個 initiative（非機敏含 4 個內建原則；中度機敏含 21 個內建原則及 2 個自訂原則），預設**不指派**。中度機敏 initiative 的區域、Storage、Cosmos DB、Key Vault、AI Search 及 Application Insights 原則會檢查整個訂用帳戶內符合條件的資源，不只 Foundry 資源。範本、initiative 與指派已做靜態檢查與文件審閱，仍未在租用戶部署或驗證；個別原則的租用戶測試結果不代表這些 repo 定義已驗證。部署前應先在測試範圍確認相依、版本與效果。

[![部署至 Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Fpichuang%2Fmoda-ai-internal-control%2Fmain%2Fplatforms%2Fazure%2Ftemplates%2Fazuredeploy.json)

部署需要訂用帳戶層級的原則定義、initiative、指派及部署寫入權限。最小內建角色可從 [`Resource Policy Contributor`](https://learn.microsoft.com/en-us/azure/role-based-access-control/built-in-roles/management-and-governance#resource-policy-contributor) 開始確認。先確認目標名稱沒有既有同名定義或指派，避免覆寫。

只有在指派中度機敏 initiative 時，才須輸入 Log Analytics 工作區完整資源 ID。`allowedLocations`、`allowedPublishers`、`allowedAssetIds` 及 `permittedDestinations` 預設空陣列：空的原則模型清單會使模型不合規；空區域清單會使受管資源不合規；出站清單也需依實際需求填寫。這與帳戶的 `properties.instant.modelAllowList` 不同；單次實測中，更新請求接受後約 36 秒 instant access 仍可用，約 3 分 39 秒起取樣時已被停用，時間不是服務保證，詳見[租用戶實測結果](platforms/azure/lab-results.md)。

`assignNonSensitive` 與 `assignModerateSensitive` 預設為 `false`；設為 `true` 才會在**整個訂用帳戶**指派相應 initiative，兩者同時啟用會同時套用。需要依資料分級隔離時，請另行設計較窄範圍，不要假設兩個指派會自動區分資源。原則效果固定為 Audit 或 AuditIfNotExists；不建立受控識別、remediation 或角色指派。`55d1f543` 的範本效果為 AuditIfNotExists，要求啟用 `audit` 類別群組並停用 `allLogs`；既有資源若啟用 `allLogs` 或個別診斷類別，可能被判為不合規。該原則定義的預設效果是 DeployIfNotExists（DINE），但範本指派沒有 identity；此情境能否成功建立尚未確認。若要改用 DINE 或 Modify，須另加 assignment identity、location 及所需角色；`55d1f543` 的受控識別需要 Log Analytics Contributor。這些變更路徑未在租用戶實測。

實測曾觀察到只啟用 Audit 類別的帳戶顯示診斷設定合規，沒有診斷設定的帳戶則不合規；實測原文未記載使用哪個內建定義，因此不能將此結果歸因於 `55d1f543` 或其他特定定義。合規也不代表其他診斷類別已啟用，應逐類確認。詳見[租用戶實測結果](platforms/azure/lab-results.md)。

中度機敏 initiative 的 approved tools 清單預設為空，會使有工具的 agent 顯示不合規；denied tools 清單預設為空，沒有封鎖效果。請先評估工具清單與適用性，避免把 Audit 結果誤認為已強制阻擋。

### Azure Portal

1. 選取上方按鈕，確認載入的範本與來源。
2. 或在 Portal 搜尋「部署自訂範本」，選取「在編輯器中建立您自己的範本」，載入本專案的 [azuredeploy.json](platforms/azure/templates/azuredeploy.json) 並儲存。
3. 選擇目標訂用帳戶與部署位置；若指派中度機敏 initiative，填入工作區資源 ID 及核准清單。只有明確需要指派時才將相應參數設為 `true`。
4. 檢查範本及參數，取得授權後部署。完成後在 Azure Policy 確認定義、initiative 及是否有預期的指派。

### Azure CLI

從儲存庫根目錄執行；替換尖括號內的值。`--location` 是部署紀錄的位置，並非模型處理地點。以下先預覽，再經授權後建立；不執行任何指派。

```bash
az deployment sub what-if \
  --subscription '<訂用帳戶>' \
  --location '<部署位置>' \
  --template-file platforms/azure/templates/azuredeploy.json

az deployment sub create \
  --subscription '<訂用帳戶>' \
  --location '<部署位置>' \
  --template-file platforms/azure/templates/azuredeploy.json
```

確定需要指派時，加上 `--parameters` 並提供 `assignNonSensitive=true` 或 `assignModerateSensitive=true`，以及適用的允許清單。先在測試範圍核對政策結果與影響。

以下範例指派中度機敏 initiative，因此必須提供 Log Analytics 工作區完整資源 ID。此範例將 `allowedPublishers` 留空，只依 `allowedAssetIds` 核准模型；將 `eastus2`、模型資產 URI 與允許的目的地換成經核准的值。兩個模型清單都空白時，所有模型都會不合規。

```bash
az deployment sub create \
  --subscription '<訂用帳戶>' \
  --location '<部署位置>' \
  --template-file platforms/azure/templates/azuredeploy.json \
  --parameters \
    'logAnalyticsResourceId=<工作區完整資源 ID>' \
    'assignModerateSensitive=true' \
    'allowedLocations=["eastus2"]' \
    'allowedPublishers=[]' \
    'allowedAssetIds=["azureml://registries/azure-openai/models/gpt-5/"]' \
    'permittedDestinations=["api.example.com"]'
```

將 `assign*` 參數改回 `false` 只會略過該指派資源，不會移除先前建立的指派；如需移除，請按下方清理步驟確認並處理。

Instant access（Preview）目前僅支援 West US 3 的 Foundry project。**文件、未測：**Azure Policy 可在訂用帳戶層級停用 instant access，也可限制特定模型或供應者。更新帳戶 `instant` 設定時，若省略 `routing` 或 `raiPolicyName`，兩者會重設；`modelAllowList` 會以新清單取代舊清單，不會合併。模型路由文件在 Auto 情境說明，設定變更最多可能需 15 分鐘才傳播至所有請求；是否同樣適用於一般 instant access，文件未明寫，本次也未測。單次實測中，限制部署 SKU 的原則擋下 GlobalStandard 部署時，未部署的模型仍可呼叫；這次沒有測其他原則對 instant access 的效果。設定帳戶 `properties.instant.modelAllowList: []` 可停用 instant access；單次觀察約 3 分 39 秒後取樣時已生效，不是固定生效時間。文件另指出 Auto（未部署的 model router）可在所有 model router 支援區域使用，不受 instant access 的 West US 3 限制；本 repo 未測。詳見[租用戶實測結果](platforms/azure/lab-results.md)、[Instant access 文件](https://learn.microsoft.com/azure/foundry/concepts/instant-models)及[模型路由原則文件](https://learn.microsoft.com/azure/foundry/how-to/model-router-policy#govern-auto)。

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
