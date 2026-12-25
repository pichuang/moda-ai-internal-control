# Azure 操作指南：低度機敏與中度機敏

先確認資料能交給哪種環境，再建立 Azure Policy 稽核。下面的指令只建立**原則定義**（要檢查什麼）、**原則組**（initiative，要一起檢查哪些項目）和**指派**（在哪裡開始檢查）。原則只報告設定問題，不會改設定、擋流量或核准資料上線。這是非官方實作參考，請以[數位發展部範本][moda]和機關自己的法規、契約及內控要求為準。

| 問題 | 低度機敏／非機敏 | 中度機敏 |
| --- | --- | --- |
| 資料可放在哪裡？ | 只有機關確認符合範本「非機敏」定義的資料，才可走這條路；開放環境可以使用。 | 只可使用封閉式環境或機關可控之開放環境。一般公開服務或只受一般服務條款約束的環境不足。見[範本第六至八點][moda]。 |
| 這組原則會查什麼？ | [4 條原則][low-set]：金鑰驗證是否停用、有無診斷設定、模型是否核准、是否使用預覽版模型。 | [23 條原則][mid-set]：包含左欄，再查資源區域、模型部署類型、私人連線、公用網路、指定日誌工作區、周邊服務及 Agent 工具／出站設定。 |
| 需要自己補什麼？ | 分級、是否可使用該服務、必要的個資評估、產出覆核。 | 除左欄外，還須確認帳號權限、網路與資料流向、加密、契約及可查證紀錄；使用高風險 Agent 時須設人工審核等措施。見[範本第四、七、十點][moda]。 |

混用不同等級的資料時，應把資料導向各自適用的環境；不能區隔就按最高等級辦理。高度機敏或依法不得使用 AI 的資料不適用以下路徑。[範本第五、八點][moda]

## 共同準備

1. **請機關權責單位確認分級、用途與服務。**使用真實資料前，先用假資料。涉及個資時，先按機關個資保護制度事前評估。規劃自行開發、委外建置、採購或重大功能變更時，填寫附表二；即使判為無顯著風險也要留存。日常使用至少要有人覆核產出；正式上線另確認公告、標示及事件通報義務。[範本第三、四、十一至十四點][moda]
2. **選擇測試訂用帳戶及權限。**請管理員授予目標訂用帳戶的 **Resource Policy Contributor**（或已有 **Owner**），並確認可讀取目標資源。需要改 Foundry、網路、日誌或存取權限時，另請有權限的管理員操作。中度機敏的原則也會檢查訂用帳戶內符合條件的其他資源。若只想檢查單一資源群組，不要開啟範本的指派開關；可先只匯入定義，再於 Portal 按實際範圍[指派原則組][assignment]。[角色權限][role]、[中度機敏原則組][mid-set]
3. **登入並選定範圍。**安裝 [Azure CLI][cli] 後，從儲存庫根目錄在 Bash 執行下列指令。把 `SUBSCRIPTION` 換成目標訂用帳戶 ID，把 `DEPLOY_LOCATION` 換成機關核准的 Azure 區域。這只是 ARM **部署紀錄**的位置，不是 Foundry 資源或模型處理的地點。[訂用帳戶部署][deploy]

```bash
az login
SUBSCRIPTION='<目標訂用帳戶 ID>'
SCOPE="/subscriptions/$SUBSCRIPTION"
DEPLOY_LOCATION='<機關核准的部署紀錄區域代碼>'
TEMPLATE='platforms/azure/templates/azuredeploy.json'
az account show --subscription "$SUBSCRIPTION" --output table
```

## 低度機敏／非機敏

1. **只使用已判定為非機敏的資料。**例如已確認可公開的資料；不要拿只因「沒標機密」但仍需保護的資料來測試。確認服務與帳號符合機關規範，並由人員覆核產出。[範本第三、六、八點及附表一][moda]
2. **備妥模型清單。**這個例子使用範本預設的 `microsoft`、`openai`、`anthropic`，不按個別模型放行，也不需要 Log Analytics 工作區參數。只有機關核准這些發行者時才照用；只核准個別模型時，將 `allowedPublishers` 改成 `[]`，把核准的模型 ID 列在 `allowedAssetIds`。見[參數表](templates/README.md#參數表)與[模型目錄填法][model-policy]。

   ```bash
   ASSIGNMENT='ai-nonsensitive'
   POLICY_ARGS=(
     'assignNonSensitive=true'
     'assignModerateSensitive=false'
     'allowedPublishers=["microsoft","openai","anthropic"]'
     'allowedAssetIds=[]'
   )
   ```

3. **先預覽，再指派。**執行[部署與確認](#部署與確認)的指令。選取非機敏的指派後，查看模型核准、預覽版、金鑰及日誌各項結果。[非機敏原則組][low-set]、[Audit 效果][audit]
4. **修正並再查一次。**模型未核准或仍是 Preview，就改用機關核准的正式版本；金鑰驗證仍開啟時，先讓用戶端改用 Microsoft Entra ID 並驗證可用，再停用金鑰；未開診斷設定時，送到機關核准的日誌目的地。下一輪查看是否消除這些問題，留存結果及機關的服務使用核准紀錄。[模型原則][model-policy]、[停用金鑰驗證][local-auth]、[診斷紀錄設定][logging]
5. **需要回復時，移除這個指派。**在同一個 Bash 視窗用 `ASSIGNMENT=ai-nonsensitive` 執行[回復步驟](#回復)。[Azure CLI 原則指派][assignment-cli]

## 中度機敏

1. **先請業務、資安與契約權責人員確認使用環境。**若選機關可控之開放環境，請記錄誰能用、網路如何限制、資料往哪裡送；非使用專線或 VPN 時保護傳輸及儲存的資料。契約寫明儲存與處理地點、不用於訓練或提供第三人、保存期限及刪除方式，並確認拿得到足以查驗的報告或紀錄。若條件不齊，不要送中度機敏資料，改用能符合要求的環境。[範本第七、八點][moda]
2. **備妥核准區域、模型、工作區及出站清單。**下例列的是範本預設區域與發行者，**不是上線建議**：日本部署可能跨境，Claude 有獨立的供應商條款。先按[區域與模型怎麼選](configuration.md#區域與模型怎麼選)縮到機關核准的範圍。若只核准特定模型，用 `allowedPublishers=[]` 並填 `allowedAssetIds`。從 Azure Portal 的 Log Analytics 工作區「屬性」複製完整資源 ID（不是 Workspace ID 或金鑰）；出站清單沒有核准目的地時保持 `[]`。見[參數表](templates/README.md#參數表)。

   ```bash
   ASSIGNMENT='ai-moderate-sensitive'
   WORKSPACE_ID='<Log Analytics 工作區完整資源 ID>'
   POLICY_ARGS=(
     'assignNonSensitive=false'
     'assignModerateSensitive=true'
     'allowedLocations=["taiwannorth","japaneast","japanwest"]'
     'allowedPublishers=["microsoft","openai","anthropic"]'
     'allowedAssetIds=[]'
     "logAnalyticsResourceId=$WORKSPACE_ID"
     'permittedDestinations=[]'
   )
   ```

3. **先預覽，再指派。**執行[部署與確認](#部署與確認)的指令。除了低度路徑的檢查，再核對資源區域、模型部署類型、私人連線與共用服務的結果。依[平台設定清單](configuration.md#中度機敏檢查清單)修正，並用假資料確認合法連線可用、未授權連線被實際網路控制阻擋、稽核類別有送到指定工作區；有 Agent 的話，也實際檢查出站及人工核准。不要只看 Azure Policy 顯示「合規」就上線。[中度機敏原則組][mid-set]、[診斷紀錄][logging]、[Agent 出站原則][egress]
4. **需要回復時，移除這個指派。**在同一個 Bash 視窗用 `ASSIGNMENT=ai-moderate-sensitive` 執行[回復步驟](#回復)。先保留應留存的紀錄，不要一併刪除 Log Analytics 工作區。[Azure CLI 原則指派][assignment-cli]、[範本第七點][moda]

## 部署與確認

1. **預覽。**選好上面其中一組參數後執行 `what-if`。應看到原則定義、原則組及選定的指派，不應出現另一個新指派。若發現同名資源會被改動、想用的指派沒有出現，或服務回報無效參數，先停下修正。核准後才執行下一個區塊。[ARM What-If][what-if]

   ```bash
   az deployment sub what-if --subscription "$SUBSCRIPTION" \
     --location "$DEPLOY_LOCATION" --template-file "$TEMPLATE" \
     --parameters "${POLICY_ARGS[@]}"
   ```

2. **建立。**CLI 跑完應顯示 `Succeeded`。若用 [Azure Portal](https://portal.azure.com/) 代替 CLI，可從[首頁按鈕](../../README.md#一次匯入原則)載入範本，或從「部署自訂範本」上傳 [azuredeploy.json](templates/azuredeploy.json)；填入所選路徑的同一組參數，確認訂用帳戶及變更後再建立。[訂用帳戶部署][deploy]

   ```bash
   az deployment sub create --subscription "$SUBSCRIPTION" \
     --location "$DEPLOY_LOCATION" --template-file "$TEMPLATE" \
     --parameters "${POLICY_ARGS[@]}"
   ```

3. **確認已指派且有評估結果。**第一個查詢應回傳所選原則組、正確範圍及參數。再到 Portal 的「原則 → 合規性」點選該指派，看各項目有哪些資源被評估，核對至少一個已知符合與一個已知不符合的測試設定。若暫無資料，等待評估週期或請管理員啟動掃描後再查；查不到不等於通過。掃描並不會改資源設定，部分服務不支援隨選掃描。[合規性資料及掃描][scan]、[模型原則驗證][model-policy]

   ```bash
   az policy assignment show --subscription "$SUBSCRIPTION" \
     --scope "$SCOPE" --name "$ASSIGNMENT" \
     --query '{scope:scope,initiative:policyDefinitionId,parameters:parameters}'

   az policy state list --subscription "$SUBSCRIPTION" \
     --policy-assignment "$ASSIGNMENT" \
     --query '[].{check:policyDefinitionReferenceId,result:complianceState}' --output table
   ```

## 回復

只要停止這次稽核，就只刪除該指派。**先確認 `ASSIGNMENT`、`SCOPE` 和刪除授權**，避免刪到他人既有指派。另用上方 `show` 確認該名稱已找不到，並在 Portal 核對其他指派仍在。改回 `assignNonSensitive=false` 或 `assignModerateSensitive=false` 後重跑部署**不會**移除已存在的指派。[指派 CLI][assignment-cli]、[ARM 增量部署][incremental]

```bash
az policy assignment delete --subscription "$SUBSCRIPTION" \
  --scope "$SCOPE" --name "$ASSIGNMENT"
```

這不會回復另行修改的模型、網路或日誌設定；依機關變更紀錄逐項回復。若要移除本次新增的原則組和自訂定義，確認沒有其他引用後，再依[清理順序](templates/README.md#完整清理)處理。

[moda]: https://www-api.moda.gov.tw/File/Get/moda/zh-tw/ZV5AKaZ9MUP4uWr
[low-set]: policySetDefinitions/DataClassification/NonSensitive/azurepolicyset.json
[mid-set]: policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json
[assignment]: https://learn.microsoft.com/en-us/azure/governance/policy/assign-policy-portal
[role]: https://learn.microsoft.com/en-us/azure/role-based-access-control/built-in-roles/management-and-governance#resource-policy-contributor
[cli]: https://learn.microsoft.com/en-us/cli/azure/install-azure-cli
[deploy]: https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deploy-to-subscription
[model-policy]: https://learn.microsoft.com/en-us/azure/foundry/how-to/model-deployment-policy
[audit]: https://learn.microsoft.com/en-us/azure/governance/policy/concepts/effect-audit
[local-auth]: https://learn.microsoft.com/en-us/azure/ai-services/disable-local-auth
[logging]: https://learn.microsoft.com/en-us/azure/foundry/how-to/diagnostic-logging
[egress]: https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/govern-hosted-agent-egress-azure-policy
[what-if]: https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deploy-what-if
[scan]: https://learn.microsoft.com/en-us/azure/governance/policy/how-to/get-compliance-data
[assignment-cli]: https://learn.microsoft.com/en-us/cli/azure/policy/assignment
[incremental]: https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deployment-modes#incremental-mode
