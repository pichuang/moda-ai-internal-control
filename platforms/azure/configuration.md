# Microsoft Foundry 設定清單

用 Microsoft Foundry 選擇模型部署類型、設定私人連線與診斷紀錄，再依[操作指南](user-guide.md)用 Azure Policy 稽核。這是非官方參考；分級、契約及其他內控要求仍以[數位發展部範本][moda]和機關規範為準。

## 區域與模型怎麼選

資源放在哪裡由區域決定，提示與回應在哪裡處理由部署類型決定，兩者要分開選。要讓提示與回應留在指定的 Azure 地理區，可選 `Standard` 或區域型預留容量 `ProvisionedManaged`。

| 部署類型 | 提示與回應在哪裡處理 | 是否符合中度機敏的部署類型檢查 |
| --- | --- | --- |
| `Standard`、`ProvisionedManaged` | 指定的 Azure 地理區內 | 符合 |
| `DataZoneStandard` 等 Data Zone 類型 | 資料區內。亞太資料區包含多個國家或地區 | 不符合 |
| `GlobalStandard` 等 Global 類型 | 可能在模型有部署的任何地理區處理，不限於資源所在的地理區 | 不符合 |

來源：[部署類型與處理地點][deployment-types]、[本專案的部署類型清單][sku-rule]。

### 預設區域與模型可用性

兩級的資源區域清單預設只有 `japaneast`（日本東部）。下表依 2026-12-25 的微軟公開文件整理；若機關核准其他區域，請先查[模型區域表][azure-model-regions]，再調整清單。

| 區域 | 能不能用 Foundry | 有沒有符合中度預設檢查的部署類型 |
| --- | --- | --- |
| `japaneast`（日本東部，預設） | 可以 | 有，例如 `gpt-5.4` 的 `ProvisionedManaged`、`gpt-4o`（`2024-11-20`）的 `Standard`。完整版本與退役日期見[允許清單](moderate-sensitive-allowlist.md#日本東部有哪些模型) |
| `taiwannorth`（台灣北部） | 未列在[專案區域清單][foundry-regions]或模型區域表 | 模型區域表未列出台灣北部。 |
| `japanwest`（日本西部） | 未列在[專案區域清單][foundry-regions]，但[模型區域表][azure-model-regions]和 [Agent Service 區域表][agent-regions]有列。選用前請先確認能否建立專案。 | 模型區域表只列 Global 或 Data Zone 類型，例如 `Phi-4` 的 `GlobalStandard`。 |

上表以**日本東部**作為起點：三區中只有這裡列出符合中度機敏預設部署類型檢查的模型。部署前請確認訂用帳戶配額、區域容量及機關核准的儲存與處理地點。這組預設不是資料留台方案；若要求資料留台，須另選能滿足該要求的使用環境。

### Claude

[Claude 是 Anthropic 銷售和營運的第三方模型][claude-privacy]。請先依區域、部署類型和託管方式評估：

- **區域**：可選部分美國區域或瑞典中部；日本東部未提供，因此兩級的發行者預設未納入 Anthropic。[可用區域][partner-regions]
- **部署類型**：所有型號都有 `GlobalStandard`；部分託管在 Azure 的型號另有美國的 `DataZoneStandard`。兩種都不符合中度機敏的預設檢查。[部署類型][claude-types]
- **託管方式**：選 Hosted on Azure，提示與輸出留在 Azure；選 Hosted on Anthropic infrastructure，可能在 Azure 以外處理。兩種都適用 Anthropic 的條款，並由 Anthropic 擔任獨立的資料處理者。[資料與隱私][claude-privacy]

非機敏資料可以使用開放環境，範本也沒有依廠商禁止模型。中度機敏資料要先確認處理地點、不用於訓練、不提供第三人、保存與刪除方式都能寫進契約並查證；做不到就不要使用。[範本第七、八點][moda]

## 中度機敏檢查清單

Azure Policy 顯示「符合」後，機關仍要逐項確認下列設定、實際運作及契約條件。

| 項目 | 要確認什麼 |
| --- | --- |
| 契約與資料流向 | 把輸入、輸出、檔案、紀錄、備份和外部工具各送到哪裡列成一張表，逐項對照契約。使用 Azure 直售模型時，被標記為可能濫用的內容可能保存並由微軟授權人員審查。不能接受的機關若符合資格，可申請調整；2027 年 1 月 15 日起首次推出的模型不再適用這項調整。[範本第七點][moda]、[Azure 資料與隱私][openai-privacy]、[濫用監控][abuse] |
| 加密 | 不走專線或 VPN 時，確認傳輸和儲存都已加密。[範本第七點][moda] |
| 連線 | 用 Private Link 建立私人端點，再從核准的網路確認可連線、從其他網路確認連線遭拒。[私人連線][private-link] |
| 驗證 | 確認程式可使用 Microsoft Entra ID 後停用資源金鑰，再用舊金鑰測試，應收到 HTTP 401。變更可能要數分鐘到數小時才生效。[停用金鑰][local-auth] |
| 紀錄 | 設定診斷紀錄送到 Log Analytics，實際操作一次，再查詢確認紀錄已送達。第一批資料可能要等兩小時。[診斷紀錄][logging] |
| 不經部署就能呼叫的模型 | Foundry 有 instant access 和 Auto 兩種預覽功能，不必部署就能呼叫模型。Instant access 只在 West US 3，Auto 在日本兩區也能用，而且一律以 `GlobalStandard` 方式處理資料。[限制部署類型不會關閉 instant access](lab-results.md#這次限制部署-sku擋不住-instant-access)。不需要這兩種功能時，把帳戶的 `properties.instant.modelAllowList` 設成 `[]`。[Instant access][instant]、[Auto][auto]、[Auto 支援區域][router-regions] |
| Agent 的儲存位置 | 使用 standard setup 時，對話、檔案和索引會存在機關自己的 Cosmos DB、Storage 和 AI Search，這些資源也要一起檢查。[Agent standard setup][agent-standard] |
| Agent 的對外連線 | 先為 hosted agent 設定對外連線限制，再用 Azure Policy 稽核；指派原則不會自動建立限制。這項稽核仍是預覽版，支援日本西部，尚未支援預設的日本東部。[Agent 對外連線][egress] |

## 兩級都要由機關自己處理的事項

| 事項 | 要留下什麼 |
| --- | --- |
| 資料分級與個資評估 | 分級結果、可使用的服務和條件。涉及個資時另留事前評估。[範本第四至八點][moda] |
| 風險評估 | 附表二，以及依結果採取的措施，例如人工覆核、AI 標示、警語、契約要求和申訴管道。[範本第十一至十三點][moda] |
| 高風險 Agent | 隔離環境、專用帳號、最小權限、外部連線使用會過期的憑證、強制人工審核、第三方套件審查，以及每次啟動強制載入的安全限制與定期備份、審查的長期記憶檔。[範本第十點][moda] |
| 異常處理與訓練 | 誰能暫停服務、怎麼改用人工、多久內通報，以及定期訓練紀錄。[範本第十四、十五點][moda] |
| 核可服務清單（可選） | 附表一建議列出人員可用的生成式 AI 服務，並使用機關核發或核可的帳號。附表一由機關斟酌採用，不是強制事項。[範本附表一][moda] |

[moda]: https://www-api.moda.gov.tw/File/Get/moda/zh-tw/ZV5AKaZ9MUP4uWr
[foundry-regions]: https://learn.microsoft.com/en-us/azure/foundry/reference/region-support#foundry-projects
[agent-regions]: https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/limits-quotas-regions#supported-regions
[deployment-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types#deployment-type-comparison
[azure-model-regions]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac
[partner-regions]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-from-partners#region-availability-by-deployment-type
[claude-privacy]: https://learn.microsoft.com/en-us/azure/foundry/responsible-ai/claude-models/data-privacy
[claude-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/claude-models#deployment-types-and-regions
[sku-rule]: policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.json
[local-auth]: https://learn.microsoft.com/en-us/azure/ai-services/disable-local-auth
[private-link]: https://learn.microsoft.com/en-us/azure/foundry/how-to/configure-private-link
[agent-standard]: https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/standard-agent-setup
[egress]: https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/govern-hosted-agent-egress-azure-policy
[openai-privacy]: https://learn.microsoft.com/en-us/azure/foundry/responsible-ai/openai/data-privacy
[abuse]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/abuse-monitoring
[logging]: https://learn.microsoft.com/en-us/azure/foundry/how-to/diagnostic-logging
[instant]: https://learn.microsoft.com/en-us/azure/foundry/concepts/instant-models
[router-regions]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-router-models#supported-regions
[auto]: https://learn.microsoft.com/en-us/azure/foundry/how-to/model-router-policy#govern-auto
