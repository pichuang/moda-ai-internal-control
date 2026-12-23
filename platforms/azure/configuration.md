# Microsoft Foundry 設定清單

查證日：2026-12-23。以下是依[範本分析](../../docs/template-analysis.md)整理的技術參考，不是官方認證或合規保證。適用環境、契約及具體設定由機關認定；未盤點或實測任何環境。

## 先判斷資料等級

非機敏資料可依風險評估考慮使用 Foundry；中度機敏資料須先確認服務與契約能符合本機關可控之開放環境要求。高度機敏資料須使用封閉式環境；依法不得使用人工智慧的資料不得處理。

**推論：**公有雲共享式模型服務可能不符合封閉式環境對運算與儲存專供的要求，保留容量不等於專用硬體證明。可評估 Azure Local 與 Foundry Local 離線作業，但該功能為 Preview，仍須逐項佐證專供、不外傳、紀錄及稽核，並確認預覽條款。

## 中度機敏檢查清單

| 領域 | 設定與待確認事項 |
| --- | --- |
| 身分 | 評估停用本機驗證 `disableLocalAuth: true`，使用 Microsoft Entra ID 與最小角色範圍。生效可能需要數小時，應確認舊金鑰失效；管理權限可搭配 PIM。 |
| 網路 | 評估停用公用網路存取並使用 Private Endpoint；停用公用存取只管入站。Agent 出站另評估自備 VNet、路由與防火牆，或 managed VNet 核准清單。Managed VNet 核准出站功能限 80／443，文件所述不記錄出站流量；既有部署是否能變更網路架構須先確認。 |
| 加密 | 非採用專線或 VPN 連線時，對傳輸及儲存的資料應採取加密保護措施；確認服務使用 TLS 與靜態加密。客戶自控金鑰（CMK）並非範本一律要求；採用時須確認各相依服務。 |
| 處理地點 | 契約應明定資料儲存及處理之地點。確認模型部署類型、處理 geography 與契約約定。Global 處理範圍較廣；Data Zone 並非指定單一國家。資源位置不等於推論處理位置。 |
| 服務與資料條款 | 核對模型供應者、訓練、第三方、保存與刪除條款；Azure 直售模型文件不應直接套用其他供應者。濫用監控可含人工審查；Modified Abuse Monitoring 需申請，2027-01-15 起首次提供的模型不適用，既有核准亦然。 |
| 儲存 | Agent standard setup 使用自備 Cosmos DB、Storage 及 AI Search；CMK 各自設定。Responses API 與 hosted agent 有各自的儲存例外及限制，須核對文件與實際架構。 |
| 佐證與紀錄 | 診斷設定可送 Log Analytics，另確認稽核報告涵蓋範圍。`55d1f543` 的 `categoryGroup` 預設為 `audit`，`allLogs` 保持停用。完整任務與工具紀錄屬附表一參考事項；診斷紀錄是否含提示全文尚待實測。Tracing 及紀錄內容須依機敏程度保護。 |
| 工具與外部服務 | 使用核准清單；Bing Grounding、Web Search 與 SharePoint Grounding 有公用端點或資料邊界考量，須逐項檢查，機敏情境宜先封鎖再評估。 |
| 模型及部署 | 使用模型與部署類型原則作技術輔助；核准模型不等同於機關核准生成式 AI 服務。Instant access 使用 global quota 且不需模型部署，須另外評估控制方式。 |

**推論：**APIM 的 LLM logging 僅涵蓋經過 APIM 的模型流量，不能單憑它證明已記錄所有 agent 工具執行；Responses API 支援範圍尚待確認。

## 高風險 Agent

範本第十點適用的高風險操作，除法規另有規定外，應採行環境隔離、獨立身分、最小權限及短效憑證等防護措施。發送資訊、資料異動或其他高風險動作應在執行層設人工審核，不只依賴提示。第三方 Skill／套件先審查，系統層級安全設定應於啟動時強制載入，長期記憶須定期備份及審查。

MCP 直接工具的 `require_approval` 預設為 `always`；Toolbox 端點不強制該設定，須由 runtime 落實。Agent guardrails、工具呼叫介入點與 Foundry Memory 有 Preview 功能，使用前核對適用性。

## 限制

- 公開文件在查證日的模型區域清單未列 Taiwan North；**推論：**該清單所涵蓋的部署，其處理不在台灣區域。未查限量或未公開供應；地理位置和跨境規範須另行確認。
- 診斷紀錄內容、Instant access 能否被部署 SKU 原則阻擋、夥伴模型條款及稽核報告範圍尚未確認。Instant access 為 Preview，目前只支援 West US 3；Azure Policy 也適用於 instant access，並可在帳戶設定 `properties.instant.modelAllowList: []` 停用。**推論：**SKU 原則是否能攔截無須部署的 instant access 尚未確認。
- 範本沒有要求以 Azure Policy 落實控制；參考[原則策略](policy.md)前須評估營運影響。

## 來源

- [模型部署類型](https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types)
- [模型區域可用性](https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability)
- [資料與隱私](https://learn.microsoft.com/en-us/azure/foundry/responsible-ai/openai/data-privacy)
- [濫用監控](https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/abuse-monitoring)
- [Private Link](https://learn.microsoft.com/en-us/azure/foundry/how-to/configure-private-link)、[managed VNet](https://learn.microsoft.com/en-us/azure/foundry/how-to/managed-virtual-network)、[停用本機驗證](https://learn.microsoft.com/en-us/azure/ai-services/disable-local-auth)
- [Agent standard setup](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/standard-agent-setup)、[診斷紀錄](https://learn.microsoft.com/en-us/azure/foundry/how-to/diagnostic-logging)、[Agent tracing](https://learn.microsoft.com/en-us/azure/foundry/observability/concepts/trace-agent-concept)
- [MCP 工具](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/model-context-protocol)、[Instant access](https://learn.microsoft.com/en-us/azure/foundry/concepts/instant-models)
- [Foundry Local 離線作業](https://learn.microsoft.com/en-us/azure/azure-arc/agents-tools-foundry-local/disconnected-operations/overview-disconnected)
