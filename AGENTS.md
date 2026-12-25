# 維護與延伸指南

## 目的與命名

本專案整理人工智慧內控參考與平台實作範例，不代表官方要求或合規保證。根目錄及共用文件採中立命名；平台特定政策、設定與範本放在 `platforms/<平台>/`。

## 目錄與來源

- `docs/`：來源範本分析。
- `platforms/azure/policyDefinitions/`：每個自訂原則一個資料夾，完整定義在 `azurepolicy.json`。
- `platforms/azure/policySetDefinitions/`：按資料分級保存 initiative；內建原則只引用 ID。
- `platforms/azure/policyAssignments/`：按資料分級保存指派設定。
- `platforms/azure/templates/azuredeploy.bicep`：訂用帳戶匯入範本來源；旁邊的 `azuredeploy.json` 是編譯產物，不可手改。
- `platforms/azure/policyDefinitions/**/azurepolicy.rules.json` 與 `azurepolicy.parameters.json`：由完整自訂定義產生的 CLI 匯入檔，不可手改。
- `platforms/azure/tools/build.py`：產生 CLI 匯入檔並編譯 Bicep。
- [租用戶實測結果](platforms/azure/lab-results.md)：個別原則行為的租用戶實測結果與限制；不代表本 repo 的 JSON、initiative 或匯入範本已部署驗證。

在儲存庫根目錄重建並檢查：

```bash
python3 platforms/azure/tools/build.py
python3 -c 'import json,pathlib; [json.loads(p.read_text()) for p in pathlib.Path(".").rglob("*.json")]'
git diff --check
git diff --exit-code
```

最近一次驗證使用 Azure CLI 2.94.1 與 Bicep CLI 0.36.1；最低支援版本尚未確認。最後一項檢查請在提交後的乾淨工作樹執行，以確認產生檔與來源一致。

## Fork 後檢查

- 在 `README.md` 更新 Deploy to Azure 按鈕與範本 raw URL，並在 `platforms/azure/user-guide.md` 更新 `git clone` 網址，指向自己的儲存庫及主分支。
- 更改原則、initiative 與指派名稱前綴：同步檢查 `platforms/azure/templates/README.md` 的清理範例與名稱長度說明、`platforms/azure/user-guide.md` 的 `ASSIGNMENT` 與內文中的指派名稱、`platforms/azure/templates/azuredeploy.bicep`、`platforms/azure/policySetDefinitions/DataClassification/NonSensitive/azurepolicyset.json`、`platforms/azure/policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json`、`platforms/azure/policyAssignments/DataClassification/NonSensitive/azurepolicyassignment.json`、`platforms/azure/policyAssignments/DataClassification/ModerateSensitive/azurepolicyassignment.json`、`platforms/azure/policy.md` 及兩份自訂原則 README 的 CLI 名稱。
- 調整允許 SKU：`platforms/azure/policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.json`。
- 調整允許區域、模型發行者與資產 ID：同步檢查 `platforms/azure/policySetDefinitions/DataClassification/` 下兩個 `azurepolicyset.json`，以及 `platforms/azure/templates/azuredeploy.bicep` 的範本參數及兩個指派的傳遞。
- 調整 Agent 工具及出站目的地：檢查 `platforms/azure/policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json` 與 `platforms/azure/templates/azuredeploy.bicep`。工具清單須在 `approvedTools`／`deniedTools` 引用中對照並設定內建原則參數。
- 調整診斷目的地：`platforms/azure/policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json` 的 `logAnalyticsResourceId` 參數映射，以及 `platforms/azure/templates/azuredeploy.bicep`。
- 調整資料分級對應：`platforms/azure/policySetDefinitions/DataClassification/NonSensitive/azurepolicyset.json` 與 `platforms/azure/policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json`。
- 指派開關與效果：`platforms/azure/templates/azuredeploy.bicep` 的 `assign*` 預設值，以及各 initiative 檔案的效果參數。更改來源後重新執行建置指令。

## 新增內容

- 新增自訂原則時，在 `platforms/azure/policyDefinitions/<類別>/<名稱>/` 建立完整 `azurepolicy.json` 與 Portal／CLI `README.md`，在適用的 `platforms/azure/policySetDefinitions/` initiative 加入引用，並更新 `platforms/azure/templates/azuredeploy.bicep` 載入與 ID 替換；執行 build 產生 CLI 匯入檔。內建原則只加定義 ID，不複製其定義。
- 新增平台時，在 `platforms/` 建立專屬目錄，將平台專有的設定、原則和匯入範本留在該目錄，並更新根目錄導覽。

## 安全與驗證

- 不提交密碼、權杖、租用戶識別資訊、IP 或內部資源名稱。
- 指派預設關閉，新增政策先以 Audit 起步。改用 Modify 或 DeployIfNotExists 前，須設計 assignment identity、location 與必要角色；`55d1f543` 的 DeployIfNotExists 需要 Log Analytics Contributor。
- 未在租用戶部署或驗證的內容，須明確標示未實測；不要把範本編譯或靜態檢查描述為部署驗證。
