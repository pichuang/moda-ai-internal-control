# Azure 操作指南：非機敏與中度機敏

依[數位發展部範本][moda]選定資料分級與使用環境，再用 Azure Policy 稽核區域、模型和存取設定，並在入口網站查看需要處理的項目。這份 Azure 範本只稽核，不會修改設定或阻擋部署。檢查全部通過，也不代表機關已符合數位發展部範本；其他要求仍須由機關確認。

## 先判斷資料等級

| 你的資料 | 走哪一條 |
| --- | --- |
| 不屬於中度或高度機敏，例如未列機密等級且可以對外提供或公開 | [非機敏](#非機敏) |
| 一般個資、一般公務機密、依法應保密，或涉及機關業務的機敏資訊 | [中度機敏](#中度機敏) |
| 國家機密中的極機密與機密、病歷等特種個資，或其他保密需求較高的資料 | 高度機敏，只能用封閉式環境，不適用本指南 |
| 依法不得複製或不得用於 AI | 不能使用 AI |

機關內部分級若與範本不同，仍須依資料內容判斷；一般個資或業務機敏資訊要走中度機敏。不同等級的資料混用時，要區隔使用環境；分不開時，按最高等級辦理。拿不準就先問機關的權責單位。使用環境另有法規規定時，從其規定。[範本第五、六、八點][moda]

## 非機敏

### 怎樣才符合

1. **資料確實是非機敏**：確認不屬於中度或高度機敏；例如未列機密等級且可對外提供或公開的資料。非機敏資料可以使用一般的開放環境。[範本第六、八點][moda]
2. **由人判斷 AI 的產出**：不能把未確認的內容直接當成行政行為，或當成公務決策的唯一依據。[範本第三點][moda]
3. **自行開發、委外或採購前，先填附表二的風險評估檢核表**：重大功能變更時也要填。沒有顯著風險也要留存；有風險就依結果採取對應措施。[範本第十一至十三點][moda]
4. **正式使用後，公布在機關的中英文網站**：自行開發、委外建置或採購的系統與服務，公布服務名稱、具體用途和 AI 運用摘要，並在新增、變更或停止使用時更新。國家機密或依法限制公開的情形除外。[範本第三點][moda]

### 在 Azure 怎麼做

1. 用[開啟檢查](#開啟檢查)的步驟，把 `assignNonSensitive` 設為 `true`。資源區域預設是日本東部；若機關已核准其他區域，填入 `allowedLocations`。
2. 等結果出來，照下表修正。這 [5 項檢查][low-set]是本專案選的基本設定，不是範本條文。

| 檢查項目 | 出現「不符合」時怎麼修 |
| --- | --- |
| `disableKeys`：是否已停用金鑰驗證 | 將程式切換至 Microsoft Entra ID，確認可以呼叫模型後，再停用資源金鑰。[停用金鑰][local-auth] |
| `diagnosticLogs`：診斷設定是否有日誌項目 | 在 Foundry 資源的「診斷設定」至少啟用一個日誌類別並選擇目的地，不要只選指標（metrics），再到目的地確認紀錄送達。這條原則只看診斷設定的日誌項目（`logs`），不檢查類別是否啟用，也不檢查紀錄是否送達。[診斷紀錄][logging]、[原則定義][diagnostic-rule] |
| `approvedModels`：模型是否在核准清單 | 改用核准的模型；若機關已核准這個模型，就把它加進清單。[參數說明](templates/README.md#參數表) |
| `modelEligibility`：是否用了預覽版模型 | 改用正式版（GA）模型。[模型原則][model-policy] |
| `allowedLocations`：資源是否放在核准區域 | 若要加進清單，先取得機關核准；否則依資源支援的方式移轉或在核准區域重建。[區域清單的限制](templates/README.md#區域清單管不到什麼) |

## 中度機敏

### 怎樣才符合

中度機敏只能用**封閉式環境**或**機關可控之開放環境**，不能用一般公開的 AI 服務。選擇機關可控之開放環境時，下面四項都要做到。封閉式環境的條件更嚴，見[範本分析](../../docs/template-analysis.md#資料與環境)。[範本第七、八點][moda]

| 範本要求 | 你要做什麼 | Azure 會幫你查什麼 |
| --- | --- | --- |
| **管得到帳號和資料流向** | 列出誰能使用、誰能改設定；只開放核准的網路；列出資料會送到哪些服務。 | 金鑰登入、公用網路、私人連線、資源區域、Agent 工具與對外連線 |
| **資料有加密** | 不走專線或 VPN 時，傳輸和儲存都要加密。 | 由機關確認加密方式；此範本未納入加密稽核 |
| **契約寫清楚** | 寫明儲存與處理地點、不得用於訓練或提供第三人、保存多久、怎麼刪除。 | 由機關核對契約；Azure Policy 稽核的是資源設定 |
| **拿得到證據** | 取得服務報告、稽核報告或存取紀錄，並確認紀錄真的有進來。 | 紀錄是否送到指定的 Log Analytics 工作區 |

[非機敏](#非機敏)的第 2 至 4 項也要做。涉及個資時，先按機關的個資管理制度評估；使用會對外發送、改資料或影響民眾權益的 Agent 時，另加人工審核等措施。[範本第三、四、十至十三點][moda]

### 先看區域與模型限制

- **從日本東部選擇支援的模型**：兩級的 `allowedLocations` 預設都是 `japaneast`。若機關指定其他區域，先查 Foundry 的[專案區域清單][foundry-regions]和 [Azure 直售模型區域表][model-regions]；兩表目前都未列出台灣北部。
- **用部署類型選擇處理範圍**：若提示與回應須在指定的 Azure 地理區內處理，請選 `Standard` 或 `ProvisionedManaged`。`GlobalStandard` 可能將請求送往模型有部署的其他地理區。`allowedLocations` 只檢查資源位置；使用機關可控之開放環境時，仍須在契約載明儲存與處理地點，若要求資料留台也須另行確認。[範本第七點][moda]、[部署類型][deployment-types]
- **評估 Claude 時先查支援區域與託管條款**：日本東部未提供 Claude，兩級的發行者預設也未納入 Anthropic，所以 `approvedModels` 會列為不符合。在支援區域使用的 `GlobalStandard` 或部分型號的 `DataZoneStandard`（美國），也不符合中度機敏的部署類型檢查。使用前先確認實際處理地點、託管方式與 Anthropic 的條款。[Claude 可用區域][claude-regions]、[Claude 部署類型][claude-types]

日本東部可用的模型、版本與退役日期見[中度機敏允許清單](moderate-sensitive-allowlist.md)；契約注意事項見[區域與模型怎麼選](configuration.md#區域與模型怎麼選)。

### 在 Azure 怎麼做

1. 準備一個 Log Analytics 工作區，從它的「屬性」複製**資源 ID**，不是工作區 ID。完整格式是 `/subscriptions/<訂用帳戶 ID>/resourceGroups/<資源群組>/providers/Microsoft.OperationalInsights/workspaces/<工作區名稱>`。[取得工作區資源 ID][workspace-id]
2. 用[開啟檢查](#開啟檢查)的步驟，把 `assignModerateSensitive` 設為 `true`，並在 `logAnalyticsResourceId` 貼上資源 ID。區域和模型清單改成機關核准的範圍。
3. 等結果出來，先處理[兩級共用的 5 項檢查](#在-azure-怎麼做)，再照下表修正。整組共 [23 項][mid-set]。
4. 用假資料測試：核准的人和網路連得到，未核准的連不到，紀錄也進了工作區。再加上契約和佐證都齊全，才放入真實資料。

| 檢查項目 | 出現「不符合」時怎麼修 |
| --- | --- |
| `privateLink`、`disablePublicNetwork` | 用 Azure Private Link 建立私人端點，確認核准的虛擬網路可連線後，再關閉公用網路存取。[私人連線][private-link] |
| `logsToWorkspace` | 在診斷設定選指定的工作區。這條原則要求有啟用的 `audit` 類別群組和停用的 `allLogs` 類別群組，只選個別紀錄類別不算。[原則定義][workspace-rule] |
| `allowedDeploymentSkus` | 從核准區域選擇支援的模型與版本。按用量計費選區域型 `Standard`；需要預留容量選 `ProvisionedManaged`，並先確認配額。[部署類型][deployment-types]、[模型區域表][model-regions] |
| `storage…`、`cosmos…`、`search…`、`vault…`、`insights…` | 這些是 Storage、Cosmos DB、AI Search、Key Vault 和 Application Insights。依項目名稱關閉公用網路或金鑰登入、改用私人連線，或開啟刪除保護。 |
| `approvedTools` | 預設沒有核准任何工具。這條原則會檢查 Agent 或 Toolbox 設定中列出的工具，不檢查 hosted agent 程式碼。請維護者把核准的工具加進[原則組][mid-set]。 |
| `hostedAgentEgress`、`raiEgress` | 把核准的對外目的地填入 `permittedDestinations`，並替 hosted agent 設定對應的連線限制。格式見[參數表](templates/README.md#參數表)。[Agent 對外連線][egress] |

## 開啟檢查

**事前準備**：向管理員取得目標訂用帳戶的 **Resource Policy Contributor** 或 **Owner** 角色。檢查範圍是整個訂用帳戶，建議先用測試訂用帳戶。[角色說明][role]

### 方法一：用網頁（建議）

1. 按首頁的[部署至 Azure](../../README.md#開啟-azure-檢查)按鈕並登入。
2. 選擇訂用帳戶。「區域」只是存放這次部署紀錄的地方，不影響 AI 在哪裡處理資料。[訂用帳戶部署][deploy]
3. 依資料等級填參數。網頁會把名稱拆開顯示，例如 `assignNonSensitive` 會變成 **Assign Non Sensitive**。[部署按鈕][deploy-button]

   **非機敏**：將 **Assign Non Sensitive** 設為 `true`。若機關核准的區域不是只有日本東部，填寫 `allowedLocations`；不必填工作區資源 ID。

   **中度機敏**：將 **Assign Moderate Sensitive** 設為 `true`，在工作區資源 ID 欄位（`logAnalyticsResourceId`）貼上完整 ID，並依機關核准的範圍填區域和模型。另一個指派開關維持 `false`。[參數表](templates/README.md#參數表)
4. 按「檢閱 + 建立」，核對後按「建立」。

### 方法二：用指令

在 [Azure Cloud Shell][cloud-shell] 的 Bash 執行，不用另外安裝工具。先換掉 `<…>` 的內容：

```bash
git clone https://github.com/pichuang/moda-ai-internal-control.git
cd moda-ai-internal-control
SUBSCRIPTION='<訂用帳戶 ID>'
LOCATION='japaneast'   # 只決定部署紀錄放哪裡
```

選**一組**參數：

```bash
# 非機敏
ASSIGNMENT='moda-ai-nonsensitive'
POLICY_ARGS=('assignNonSensitive=true')
```

```bash
# 中度機敏
ASSIGNMENT='moda-ai-moderate-sensitive'
POLICY_ARGS=(
  'assignModerateSensitive=true'
  'logAnalyticsResourceId=<Log Analytics 工作區資源 ID>'
  # 下兩行可省略：第一行明填兩級共用的區域預設；第二行示範只核准 OpenAI
  'allowedLocations=["japaneast"]'
  'allowedPublishers=["OpenAI","openai"]'
)
```

先預覽。清單應該只有原則定義、原則組和你選的那一個指派；出現其他變更就先停下來。[What-If][what-if]

```bash
az deployment sub what-if --subscription "$SUBSCRIPTION" --location "$LOCATION" \
  --template-file platforms/azure/templates/azuredeploy.json \
  --parameters "${POLICY_ARGS[@]}"
```

確認後建立，看到 `Succeeded` 就完成：

```bash
az deployment sub create --subscription "$SUBSCRIPTION" --location "$LOCATION" \
  --template-file platforms/azure/templates/azuredeploy.json \
  --parameters "${POLICY_ARGS[@]}" --query properties.provisioningState
```

## 看結果

在 Azure 入口網站搜尋「原則」，開啟「合規性」，點選「人工智慧內控：非機敏」或「人工智慧內控：中度機敏」。若有同名項目，確認指派資源名稱分別是 `moda-ai-nonsensitive` 或 `moda-ai-moderate-sensitive`。新的檢查約 5 分鐘後開始，資源多時要更久；之後每 24 小時重查一次。沒有資料代表還沒查完，不代表通過。[合規性資料][scan]

<details>
<summary>檢查項目與原則名稱對照</summary>

| 檢查項目 | 原則名稱 |
| --- | --- |
| `disableKeys` | Azure AI Services resources should have key access disabled (disable local authentication) |
| `diagnosticLogs` | Diagnostic logs in Azure AI services resources should be enabled |
| `approvedModels` | Foundry model deployments should only use approved models |
| `modelEligibility` | Foundry model deployments should meet eligibility requirements |
| `privateLink` | Azure AI Services resources should use Azure Private Link |
| `logsToWorkspace` | Enable logging by category group for Cognitive Services (microsoft.cognitiveservices/accounts) to Log Analytics |
| `cosmosDisableKeys` | Cosmos DB database accounts should have local authentication methods disabled |
| `allowedLocations` | Allowed locations |
| `storagePublicNetwork` | Storage accounts should disable public network access |
| `storageSharedKey` | Storage accounts should prevent shared key access |
| `cosmosPublicNetwork` | Azure Cosmos DB should disable public network access |
| `searchPublicNetwork` | Azure AI Search services should disable public network access |
| `searchDisableKeys` | Azure AI Search services should have local authentication methods disabled |
| `vaultPurgeProtection` | Key vaults should have deletion protection enabled |
| `vaultPrivateLink` | Azure Key Vaults should use private link |
| `insightsPublicNetwork` | Application Insights components should block log ingestion and querying from public networks |
| `insightsEntra` | Application Insights components should block non-Azure Active Directory based ingestion. |
| `approvedTools` | [Preview]: Microsoft Foundry agents and toolboxes should only use approved tools |
| `deniedTools` | [Preview]: Microsoft Foundry agents and toolboxes should not use denied tools |
| `hostedAgentEgress` | [Preview]: Microsoft Foundry hosted agents should use compliant network guardrails |
| `raiEgress` | [Preview]: Microsoft Foundry hosted agent network guardrails should enforce baseline and endpoint restrictions |
| `allowedDeploymentSkus` | Foundry 模型部署 SKU 允許清單 |
| `disablePublicNetwork` | Foundry 停用公用網路存取 |

兩項出站預覽原則在 [Microsoft Learn][egress] 和公開定義中的名稱不同。若找不到，可用原則定義 ID 核對：[`d279dbb1-e60e-4ca0-8c2f-cc7a0f46166b`][hosted-egress-rule] 是 `hostedAgentEgress`；[`0cfd954d-079f-447f-91bf-89889e9d1de0`][rai-egress-rule] 是 `raiEgress`。

</details>

也可以用指令列出每個資源的結果：

```bash
az policy state list --subscription "$SUBSCRIPTION" --policy-assignment "$ASSIGNMENT" \
  --query '[].{check:policyDefinitionReferenceId,result:complianceState,resource:resourceId}' \
  --output table
```

## 停止檢查

在「原則」的「合規性」找到該指派，按右側的 `…`，選「刪除指派」。只刪自己建立的那一個。[刪除指派][assignment]

也可以使用前面所選的 `ASSIGNMENT`，明確指定訂用帳戶範圍來[刪除指派][assignment-cli]：

```bash
az policy assignment delete --subscription "$SUBSCRIPTION" \
  --scope "/subscriptions/$SUBSCRIPTION" --name "$ASSIGNMENT"
```

若曾用舊版範本，重新部署會以新版名稱建立指派，舊指派 `ai-nonsensitive` 或 `ai-moderate-sensitive` 仍會留在原處。確認新版運作後，把 `ASSIGNMENT` 換成舊名稱，再執行上面的刪除指令，避免同一組原則重複稽核。

把參數改回 `false` 再部署一次**不會**停止檢查，因為部署不會刪除已存在的項目。[部署模式][incremental] 刪除指派也不會還原你改過的模型、網路或紀錄設定。要連原則定義一起移除，見[完整清理](templates/README.md#完整清理)。

[moda]: https://www-api.moda.gov.tw/File/Get/moda/zh-tw/ZV5AKaZ9MUP4uWr
[low-set]: policySetDefinitions/DataClassification/NonSensitive/azurepolicyset.json
[mid-set]: policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json
[foundry-regions]: https://learn.microsoft.com/en-us/azure/foundry/reference/region-support#foundry-projects
[model-regions]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac
[deployment-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types
[assignment]: https://learn.microsoft.com/en-us/azure/governance/policy/assign-policy-portal#clean-up-resources
[assignment-cli]: https://learn.microsoft.com/en-us/cli/azure/policy/assignment#az-policy-assignment-delete
[deploy]: https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deploy-to-subscription
[deploy-button]: https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deploy-to-azure-button
[cloud-shell]: https://learn.microsoft.com/en-us/azure/cloud-shell/get-started/ephemeral
[role]: https://learn.microsoft.com/en-us/azure/role-based-access-control/built-in-roles/management-and-governance#resource-policy-contributor
[claude-regions]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-from-partners#region-availability-by-deployment-type
[claude-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/claude-models#deployment-types-and-regions
[model-policy]: https://learn.microsoft.com/en-us/azure/foundry/how-to/model-deployment-policy
[local-auth]: https://learn.microsoft.com/en-us/azure/ai-services/disable-local-auth
[logging]: https://learn.microsoft.com/en-us/azure/foundry/how-to/diagnostic-logging
[private-link]: https://learn.microsoft.com/en-us/azure/foundry/how-to/configure-private-link
[workspace-id]: https://learn.microsoft.com/en-us/azure/azure-monitor/logs/tutorial-logs-ingestion-api
[diagnostic-rule]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/Azure%20Ai%20Services/DiagnosticLogs_Audit.json
[workspace-rule]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/Monitoring/DS_LA_cognitiveservices-accounts_DINE.json
[egress]: https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/govern-hosted-agent-egress-azure-policy
[hosted-egress-rule]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/Cognitive%20Services/HostedAgentEgressRestrictions_Audit.json
[rai-egress-rule]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/Cognitive%20Services/RaiPolicyEgressRestrictions_Audit.json
[what-if]: https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deploy-what-if
[scan]: https://learn.microsoft.com/en-us/azure/governance/policy/how-to/get-compliance-data
[incremental]: https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deployment-modes#incremental-mode
