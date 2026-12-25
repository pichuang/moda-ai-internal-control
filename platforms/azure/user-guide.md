# Azure 操作指南：低度機敏（非機敏）與中度機敏

照這份指南做兩件事：先滿足[數位發展部範本][moda]對資料與環境的要求，再讓 Azure 自動檢查相關設定。Azure 的檢查只列出問題，不會改設定、擋使用者，也不代表機關已經符合範本。

## 先判斷資料等級

| 你的資料 | 走哪一條 |
| --- | --- |
| 沒有列機密等級，而且可以對外提供或公開 | [低度機敏（非機敏）](#低度機敏非機敏) |
| 一般個資、一般公務機密、依法應保密，或涉及機關業務的機敏資訊 | [中度機敏](#中度機敏) |
| 國家機密、病歷等特種個資，或其他保密需求較高的資料 | 高度機敏，只能用封閉式環境，不適用本指南 |
| 依法不得複製或不得用於 AI | 不能使用 AI |

範本沒有「低度機敏」，最低一級叫「**非機敏**」。機關內部稱為低度機敏的資料，若仍是個資或業務機敏資訊，要走中度機敏。不同等級的資料混在一起又分不開時，按最高等級辦理。拿不準就先問機關的權責單位。[範本第五、六、八點][moda]

## 低度機敏（非機敏）

### 怎樣才符合

1. **資料確實是非機敏**：沒有列機密等級，也可以對外提供或公開。這類資料可以使用一般的開放環境。[範本第六、八點][moda]
2. **由人判斷 AI 的產出**：不能把未確認的內容直接當成行政行為，或當成公務決策的唯一依據。[範本第三點][moda]
3. **自行開發、委外或採購前，先填附表二的風險評估檢核表**：重大功能變更時也要填。沒有顯著風險也要留存；有風險就依結果採取對應措施。[範本第十一至十三點][moda]
4. **正式使用後，公布在機關的中英文網站**：國家機密或依法限制公開的情形除外。[範本第三點][moda]

### 在 Azure 怎麼做

1. 用[開啟檢查](#開啟檢查)的步驟，把 `assignNonSensitive` 設為 `true`，其他參數保留預設。
2. 等結果出來，照下表修正。這 [4 項檢查][low-set]是本專案選的基本設定，不是範本條文。

| 檢查項目 | 出現「不符合」時怎麼修 |
| --- | --- |
| `disableKeys`：是否還能用金鑰登入 | 先把程式改用 Microsoft Entra ID 登入，確認可用後再停用金鑰。[停用金鑰][local-auth] |
| `diagnosticLogs`：是否開啟紀錄 | 在 Foundry 資源的「診斷設定」新增一筆，選擇要保存的紀錄和位置。[診斷紀錄][logging] |
| `approvedModels`：模型是否在核准清單 | 改用核准的模型；若機關已核准這個模型，就把它加進清單。[參數說明](templates/README.md#參數表) |
| `modelEligibility`：是否用了預覽版模型 | 改用正式版（GA）模型。[模型原則][model-policy] |

## 中度機敏

### 怎樣才符合

中度機敏只能用**封閉式環境**或**機關可控之開放環境**，不能用一般公開的 AI 服務。選擇機關可控之開放環境時，下面四項都要做到。封閉式環境的條件更嚴，見[範本分析](../../docs/template-analysis.md#資料與環境)。[範本第七、八點][moda]

| 範本要求 | 你要做什麼 | Azure 會幫你查什麼 |
| --- | --- | --- |
| **管得到帳號和資料流向** | 列出誰能使用、誰能改設定；只開放核准的網路；列出資料會送到哪些服務。 | 金鑰登入、公用網路、私人連線、資源區域、Agent 工具與對外連線 |
| **資料有加密** | 不走專線或 VPN 時，傳輸和儲存都要加密。 | 不檢查，請自行確認 |
| **契約寫清楚** | 寫明儲存與處理地點、不得用於訓練或提供第三人、保存多久、怎麼刪除。 | 不檢查，請自行確認 |
| **拿得到證據** | 取得服務報告、稽核報告或存取紀錄，並確認紀錄真的有進來。 | 紀錄是否送到指定的 Log Analytics 工作區 |

[低度機敏](#低度機敏非機敏)的第 2 至 4 項也要做。涉及個資時，先按機關的個資管理制度評估；使用會對外發送、改資料或影響民眾權益的 Agent 時，另加人工審核等措施。[範本第三、四、十至十三點][moda]

### 先看懂三個預設值

- **台灣北部不能放 Foundry**：`taiwannorth` 在允許清單裡，但 Foundry 的[專案區域清單][foundry-regions]和[模型區域表][model-regions]都沒有它。它適用於放在台灣的其他 Azure 資源。
- **用日本區域，就是把資料放到日本**：範本沒有規定資料必須留在台灣，但契約要寫明儲存與處理地點。機關不允許資料出境時，請移除 `japaneast` 和 `japanwest`；移除後，清單裡就沒有能放 Foundry 的區域。另外，部署類型若選 `GlobalStandard`，資料可能送到任何 Azure 區域處理，不會只留在日本。[範本第七點][moda]、[部署類型][deployment-types]
- **照預設值，Claude 會被列為不符合**：清單允許 Anthropic，所以發行者這項會過；但 Claude 沒有在這三個區域提供，也沒有 `Standard` 或 `ProvisionedManaged` 部署類型，另外兩項不會過。範本沒有禁止 Claude。要用的話，先由機關核准實際的處理地點和 Anthropic 的條款；不用就把 Anthropic 從清單移除。[Claude 可用區域][claude-regions]、[Claude 部署類型][claude-types]

三個區域各有哪些模型、契約要注意什麼，見[區域與模型怎麼選](configuration.md#區域與模型怎麼選)。

### 在 Azure 怎麼做

1. 準備一個 Log Analytics 工作區，從它的「屬性」複製**資源 ID**。格式是 `/subscriptions/…/workspaces/<名稱>`，不是工作區 ID。
2. 用[開啟檢查](#開啟檢查)的步驟，把 `assignModerateSensitive` 設為 `true`，並在 `logAnalyticsResourceId` 貼上資源 ID。區域和模型清單改成機關核准的範圍。
3. 等結果出來，先修上面的 4 個基本項目，再照下表修正。整組共 [23 項][mid-set]。
4. 用假資料測試：核准的人和網路連得到，未核准的連不到，紀錄也進了工作區。再加上契約和佐證都齊全，才放入真實資料。

| 檢查項目 | 出現「不符合」時怎麼修 |
| --- | --- |
| `privateLink`、`disablePublicNetwork` | 先建立私人端點並確認連得到，再關閉公用網路。[私人連線][private-link] |
| `logsToWorkspace` | 在診斷設定選指定的工作區，類別群組開啟 `audit`、關閉 `allLogs`。[原則定義][workspace-rule] |
| `allowedLocations` | 資源放在清單以外的區域。機關核准就加進清單，否則改到核准的區域重建。 |
| `allowedDeploymentSkus` | 部署類型改成 `Standard` 或 `ProvisionedManaged`，讓模型在指定的地理區內處理。[部署類型][deployment-types] |
| `storage…`、`cosmos…`、`search…`、`vault…`、`insights…` | 這些是 Storage、Cosmos DB、AI Search、Key Vault 和 Application Insights。依項目名稱關閉公用網路或金鑰登入、改用私人連線，或開啟刪除保護。 |
| `approvedTools` | 預設沒有核准任何工具，所以用到工具的 Agent 都會列出。請維護者把核准的工具加進[原則組][mid-set]。 |
| `hostedAgentEgress`、`raiEgress` | 把核准的對外網址填入 `permittedDestinations`，並替 Agent 設定對應的連線限制。[Agent 對外連線][egress] |

## 開啟檢查

**事前準備**：向管理員取得目標訂用帳戶的 **Resource Policy Contributor** 或 **Owner** 角色。檢查範圍是整個訂用帳戶，建議先用測試訂用帳戶。[角色說明][role]

### 方法一：用網頁（建議）

1. 按首頁的[部署至 Azure](../../README.md#開啟-azure-檢查)按鈕並登入。
2. 選擇訂用帳戶。「區域」只是存放這次部署紀錄的地方，不影響 AI 在哪裡處理資料。[訂用帳戶部署][deploy]
3. 依資料等級填參數。網頁會把名稱拆開顯示，例如 `assignNonSensitive` 會變成 Assign Non Sensitive。[部署按鈕][deploy-button]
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
# 低度機敏（非機敏）
ASSIGNMENT='ai-nonsensitive'
POLICY_ARGS=('assignNonSensitive=true')
```

```bash
# 中度機敏
ASSIGNMENT='ai-moderate-sensitive'
POLICY_ARGS=(
  'assignModerateSensitive=true'
  'logAnalyticsResourceId=<Log Analytics 工作區資源 ID>'
  # 只允許日本東部、只允許 OpenAI 的寫法；要用預設值就刪掉這兩行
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

在 Azure 入口網站搜尋「原則」，開啟「合規性」，點選「人工智慧內控：非機敏」或「人工智慧內控：中度機敏」。新的檢查約 5 分鐘後開始，資源多時要更久；之後每 24 小時重查一次。沒有資料代表還沒查完，不代表通過。[合規性資料][scan]

<details>
<summary>檢查項目與網頁顯示名稱對照</summary>

| 檢查項目 | 網頁顯示名稱 |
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

</details>

也可以用指令列出每個資源的結果：

```bash
az policy state list --subscription "$SUBSCRIPTION" --policy-assignment "$ASSIGNMENT" \
  --query '[].{check:policyDefinitionReferenceId,result:complianceState,resource:resourceId}' \
  --output table
```

## 停止檢查

在「原則」的「合規性」找到該指派，按右側的 `…`，選「刪除指派」。只刪自己建立的那一個。[刪除指派][assignment]

把參數改回 `false` 再部署一次**不會**停止檢查，因為部署不會刪除已存在的項目。[部署模式][incremental] 刪除指派也不會還原你改過的模型、網路或紀錄設定。要連原則定義一起移除，見[完整清理](templates/README.md#完整清理)。

[moda]: https://www-api.moda.gov.tw/File/Get/moda/zh-tw/ZV5AKaZ9MUP4uWr
[low-set]: policySetDefinitions/DataClassification/NonSensitive/azurepolicyset.json
[mid-set]: policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json
[foundry-regions]: https://learn.microsoft.com/en-us/azure/foundry/reference/region-support#foundry-projects
[model-regions]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac
[deployment-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types
[assignment]: https://learn.microsoft.com/en-us/azure/governance/policy/assign-policy-portal#clean-up-resources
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
[workspace-rule]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/Monitoring/DS_LA_cognitiveservices-accounts_DINE.json
[egress]: https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/govern-hosted-agent-egress-azure-policy
[what-if]: https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deploy-what-if
[scan]: https://learn.microsoft.com/en-us/azure/governance/policy/how-to/get-compliance-data
[incremental]: https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deployment-modes#incremental-mode
