# Microsoft Foundry 設定清單

先確認資料能到哪裡、誰能處理，再選區域、模型及部署類型。**原則檢查的是 Azure 設定；資料實際去向要看模型、部署方式、外部工具及契約。**這是非官方實作參考，請按[數位發展部範本][moda]及機關規範判定使用環境。設定清單供[操作指南](user-guide.md)選值與驗收。

## 區域與模型怎麼選

`taiwannorth`（台灣北部）、`japaneast`（日本東部）、`japanwest`（日本西部）是[資源區域預設值](templates/README.md#參數表)。**列在清單上，不代表該區域能部署所有模型，也不代表資料只會在該區域處理。**對 Azure 直售模型，`GlobalStandard` 可跨地理區域處理；`DataZoneStandard` 會在所選資料區內處理，APAC 不是單一國家；`Standard` 或 `ProvisionedManaged` 則在約定的 Azure 地理區內處理。先查模型版本和部署類型，再看訂用帳戶的可用配額。[部署類型與處理地點][deployment-types]、[區域可用性][azure-model-regions]

以下依 2026-12-25 查到的公開區域表整理。部署前請用相同的模型版本與部署類型再查一次。

| Azure 資源區域 | 如何讀公開可用性表 |
| --- | --- |
| `taiwannorth` | 是 [Azure 區域代碼][azure-regions]，但 Azure 直售和合作夥伴的公開模型區域表沒有列出此區。不要用它作為模型可在台灣部署或處理的依據。[Azure 直售表][azure-model-regions]、[合作夥伴表][partner-regions] |
| `japaneast` | Azure 直售表列有 `gpt-4.1-mini` 的 `Standard` 部署、`gpt-5` 和 `model-router` 的 `GlobalStandard` 部署。合作夥伴表的此區沒有列 Claude；請不要用其他模型的區域欄推斷 Claude 可用。[Azure 直售表][azure-model-regions]、[合作夥伴表][partner-regions] |
| `japanwest` | Azure 直售表列有 Microsoft 的 [`MAI-Thinking-1`][mai]，但它是 Preview，部署類型為 `GlobalStandard`。不能把 `japaneast` 的 GPT 支援套用到此區；合作夥伴表的此區也沒有列 Claude。[Azure 直售表][azure-model-regions]、[合作夥伴表][partner-regions] |

**日本與跨境。**範本第七、八點沒有一律要求在台灣處理；中度機敏若使用機關可控之開放環境，必須在契約寫明處理及儲存地點，並能查證。有台灣境內限制時，移除不符的日本區域，並另外排除不符的模型部署類型、備份、日誌及工具路徑；只留 `taiwannorth` 不能讓原本不支援的模型在台灣運作。非機敏可使用開放環境，但仍要遵守機關或業務適用的法規、契約及跨境限制。[範本第四至八點][moda]、[部署類型與處理地點][deployment-types]

**Claude 與第三方。**[Foundry 目錄][anthropic]和[模型原則文件][model-policy]列出的 Claude 發行者是 `Anthropic`。它是 Anthropic 銷售、營運的 Marketplace 模型。選 **Hosted on Azure** 時提示與輸出在 Azure 上處理；選 **Hosted on Anthropic infrastructure** 時，則可能在 Azure 或所選地理區以外處理。Anthropic 在兩種方式都是獨立的資料處理者，適用其條款。Claude 公開文件列出 `Global Standard`，以及部分 Azure 託管型號的美國 `Data Zone Standard`；這兩種 SKU 都不在本專案中度機敏的[地理區域型 SKU 稽核清單][sku-rule]。發行者命中不會取消 SKU 的不合規結果。[Claude 資料與隱私][claude-privacy]、[Claude 部署類型][claude-types]

選擇中度機敏服務前，請確認該模型與託管方式能滿足契約中的處理地點、不訓練、不提供第三人、保存及刪除要求。若機關禁止由第三方處理，或無法取得條款與證明，不要送中度機敏資料；在 `allowedPublishers` 移除相應發行者，並檢查 `allowedAssetIds` 也沒有核准它。對非機敏，範本沒有按模型發行者一律禁止，但仍須獲得機關的服務使用核准。[範本第七、八點及附表一][moda]、[Claude 資料與隱私][claude-privacy]

## 中度機敏檢查清單

| 先處理什麼 | 怎麼做、留下什麼 |
| --- | --- |
| 帳號與權限 | 列出誰可以讀資料、改設定及呼叫模型；採用 Microsoft Entra ID 與最小權限。確認應用程式已切換後再停用金鑰驗證，並從測試用戶端核對舊金鑰是否失效。[範本第七點][moda]、[停用金鑰驗證][local-auth] |
| 連線與加密 | 機關應能限制網路與資料流向。Azure 可用 Private Endpoint 與停用公用網路管入站；出站另設網路及工具限制。使用 Storage 等周邊服務時，也要逐一確認私人連線與權限。非使用專線或 VPN 時，確認傳輸與儲存的加密設定。保留核准位置可連入、非核准位置無法連入的測試紀錄。[範本第七點][moda]、[Private Link][private-link]、[中度機敏原則組][mid-set]、[Agent 出站][egress] |
| 儲存與金鑰 | 有使用 Agent standard setup 時，清冊應列入自備的 Cosmos DB、Storage 及 AI Search，逐一檢查其加密、存取權與區域。範本要求的是資料保護；是否另外用機關自控金鑰，由機關按規範與契約決定。[範本第七點][moda]、[Agent standard setup][agent-standard] |
| 契約與佐證 | 建立資料流向表，把模型輸入、輸出、檔案、日誌、備份、外部工具及供應商納入；逐項核對處理與儲存地點、資料用途、保存及刪除，保存契約、服務或稽核報告及可取用的紀錄。啟用日誌只能證明部分設定，不能取代契約佐證。[範本第七點][moda]、[Azure OpenAI 資料與隱私][openai-privacy]、[Claude 資料與隱私][claude-privacy] |
| 診斷日誌 | 將需要的類別送到機關核准的 Log Analytics 工作區，執行會產生紀錄的測試動作，再核對實際收到的類別。若要通過中度原則組對目標工作區的檢查，須啟用 `audit` 類別群組、停用 `allLogs`；只開個別類別不等同於開群組。不要為了讓原則通過而關掉必要日誌。[診斷紀錄設定][logging]、[工作區原則原始定義][workspace-rule]、[中度機敏原則組][mid-set] |
| 模型與可直接呼叫的入口 | 核對部署類型和模型版本，也檢查能否不經部署直接呼叫。個別測試中，限制部署 SKU 沒有擋下 instant access。若不需要這個功能，依官方文件管理帳戶 `modelAllowList`，再以假資料確認應停用的入口不能使用。[Instant access][instant]、[Auto 管理][auto]、[個別測試結果](lab-results.md#這次限制部署-sku擋不住-instant-access) |
| Agent 與外部服務 | 有工具就列出核准用途及目的地，並測試不該放行的請求。中度原則檢查 hosted agent 與網路防護設定，不會替你建立防火牆或擋出站。三個預設資源區域中，官方的出站原則 Preview 區域清單只列日本西部；那份清單不是實際出站管制的可用區域清單。[Agent 出站原則][egress] |

## 兩級都要由機關自己處理的事項

| 要求 | 建議留下的紀錄 |
| --- | --- |
| **判斷分級與核准服務** | 由權責單位記錄資料等級、服務與使用條件，並按機關規範核准帳號及服務。遇到個資先做事前評估；混用資料且不能分流時，按最高等級辦理。[範本第四至八點及附表一][moda] |
| **評估風險與覆核產出** | 留存附表二。依評估結果辦理必要的人工覆核、公告、透明標示、警語、採購及救濟措施，並確認適用的例外。日常不得把未確認的 AI 產出直接當作公務決策。[範本第三、十一至十三點][moda] |
| **管理高風險 Agent** | 涉及對外發送、資料異動或民眾權益時，設隔離環境、專用身分、最小權限、短效憑證與強制人工審核；審查第三方擴充，把安全限制寫進每次啟動都會載入的設定，定期備份和審查長期記憶。[範本第十點][moda] |
| **異常處置與訓練** | 指定誰能暫停功能、啟動人工備援及通報；定期辦理教育訓練。[範本第十四、十五點][moda] |

[moda]: https://www-api.moda.gov.tw/File/Get/moda/zh-tw/ZV5AKaZ9MUP4uWr
[azure-regions]: https://learn.microsoft.com/en-us/azure/reliability/regions-list
[deployment-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types#data-processing-locations
[azure-model-regions]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac
[mai]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/how-to/use-foundry-models-mai-thinking
[partner-regions]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-from-partners#region-availability-by-deployment-type
[anthropic]: https://ai.azure.com/catalog/publishers/anthropic
[model-policy]: https://learn.microsoft.com/en-us/azure/foundry/how-to/model-deployment-policy
[claude-privacy]: https://learn.microsoft.com/en-us/azure/foundry/responsible-ai/claude-models/data-privacy
[claude-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/claude-models#deployment-types-and-regions
[sku-rule]: policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.json
[local-auth]: https://learn.microsoft.com/en-us/azure/ai-services/disable-local-auth
[private-link]: https://learn.microsoft.com/en-us/azure/foundry/how-to/configure-private-link
[agent-standard]: https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/standard-agent-setup
[egress]: https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/govern-hosted-agent-egress-azure-policy
[openai-privacy]: https://learn.microsoft.com/en-us/azure/foundry/responsible-ai/openai/data-privacy
[logging]: https://learn.microsoft.com/en-us/azure/foundry/how-to/diagnostic-logging
[workspace-rule]: https://raw.githubusercontent.com/Azure/azure-policy/f00a11f/built-in-policies/policyDefinitions/Monitoring/DS_LA_cognitiveservices-accounts_DINE.json
[mid-set]: policySetDefinitions/DataClassification/ModerateSensitive/azurepolicyset.json
[instant]: https://learn.microsoft.com/en-us/azure/foundry/concepts/instant-models
[auto]: https://learn.microsoft.com/en-us/azure/foundry/how-to/model-router-policy#govern-auto
