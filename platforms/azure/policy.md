# Azure Policy 策略與自訂原則

Azure Policy 是檢查設定的工具；[數位發展部範本](../../docs/template-analysis.md)沒有指定使用它。只想部署原則時，請先看[操作指南](user-guide.md)。以下按 [Azure Policy 公開定義](https://github.com/Azure/azure-policy/tree/f00a11f/built-in-policies)列出各原則用途；個別測試方式與結果見[測試紀錄](lab-results.md)。

可使用[訂用帳戶範本](../../README.md#一次匯入原則)一次建立兩個自訂原則與兩個 initiative。非機敏 initiative 包含 4 個內建原則；中度機敏 initiative 包含 21 個內建原則及 2 個自訂原則。工具與出站 Preview 原則也包含在中度機敏 initiative。

## 指派策略

依資料等級選擇範圍及原則組。先以 [Audit](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/effect-audit) 盤點並修正，再評估 [Deny](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/effect-deny)；Deny 可阻擋不合規的新建與更新，不會自動修正既有資源。需要例外時，記下原因與期限。

Microsoft.CognitiveServices.Data 模式的模型與工具原則，其豁免範圍限制須核對，不能假設可對單一部署或 agent 豁免。

## 內建原則參考

| 目的 | 定義 ID | 注意事項 |
| --- | --- | --- |
| 停用 AI Services 金鑰 | `71ef260a-8f18-47b7-abcb-62d0673d94dc` | 先 Audit，再評估 Deny。 |
| 停用公用存取 | `47ba1dd7-28d9-4b07-a8d5-9813bed64e0c` | 預設為 Modify，會改寫新建與更新請求；未納入範本 initiative，避免指派時直接套用 Modify。 |
| Private Link | `d6759c02-b87f-42b7-892e-71b3f471d782` | Audit，沒有 Deny 效果。 |
| 診斷紀錄 | `1b4d1c4e-934c-4703-944c-27c82c06bebb` | 僅檢查是否有日誌設定，不證明類別啟用或傳到指定目的地。 |
| 日誌送 Log Analytics | `55d1f543-d1b0-4811-9663-d6d0dbc6326d` | 範本指定 AuditIfNotExists，要求啟用 `audit` 類別群組並停用 `allLogs`；既有資源若啟用 `allLogs` 或個別診斷類別，可能被判為不合規。原則定義預設 DeployIfNotExists；若改用該效果，須為指派新增受控識別、location 與 Log Analytics Contributor 角色。 |
| 核准模型 | `aafe3651-cb78-4f68-9f81-e7e41509110f` | 發行者或資產 ID 任一符合即放行；僅允許特定模型時將發行者清單留空。租用戶實測拒絕未核准模型時回 HTTP 400 `InvalidResourceProperties`，不是 HTTP 403 `RequestDisallowedByPolicy`。 |
| 禁止 Preview 模型 | `8791d062-ba96-4c34-b604-8538f7e30ca0` | 評估 `denyPreviewModels=true`。租用戶實測拒絕 Preview 模型時回 HTTP 400 `InvalidResourceProperties`，不是 HTTP 403 `RequestDisallowedByPolicy`。 |
| 資源區域 | `e56962a6-4747-49cd-b67b-bf8b01975c4c` | 只管資源位置，不保證推論處理地點。 |
| Storage 停用公用存取／共用金鑰 | `b2982f36-99f2-4db5-8eff-283140c09693`／`8c6a50c6-9ffd-4ae7-986f-5fa6111f9a54` | 公用存取 Deny 可能與資料集上傳對選定網路的需求衝突。 |
| Cosmos DB 停用本機驗證／公用存取 | `5450f5bd-9c72-4390-a9c4-a7aba4edfdd2`／`797b37f7-06b8-444c-b1ad-fc62867f335a` | 檢查相依服務與連線方式。 |
| AI Search 停用公用存取／本機驗證 | `ee980b6d-0eca-4501-8d54-f6290fd512c3`／`6300012e-e9a4-4649-b41f-a85f5c43be91` | 部分 AI Services 原則也涵蓋 Search，注意重複計算。 |
| Key Vault 刪除保護／Private Link | `0b60c0b2-2dc2-4e1c-b5c9-abbed971de53`／`a6abeaec-4d90-4a02-805f-6b26c4d3fbe9` | 使用 CMK 時評估；Private Link 版本僅 Audit，其參數為 `audit_effect`。 |
| Application Insights 公用擷取與查詢／非 Entra 擷取 | `1bc02227-0cb6-4e11-8f53-eb0b22eab7e8`／`199d5677-e4d9-4264-9465-efe1839c06bd` | 先確認私人連線；關閉金鑰擷取前，先設定受控識別與必要的監視角色，以免 tracing 中斷。 |
| 核准 Agent 工具 | `e7352ad2-6c86-4a07-9573-47f67b557ba8` | Audit；空白的核准清單會使帶工具的 agent 不合規。 |
| 禁止 Agent 工具 | `7740c22b-07ef-4bac-9f5a-e38d188f80b7` | Audit；空白的禁止清單不會命中封鎖。 |
| Hosted agent 出站目的地 | `d279dbb1-e60e-4ca0-8c2f-cc7a0f46166b` | Preview；Audit，需設定允許目的地。 |
| Responsible AI 出站目的地 | `0cfd954d-079f-447f-91bf-89889e9d1de0` | Preview；Audit，需設定允許目的地。 |

兩個模型部署內建原則各只實測拒絕 1 次，且未在原則生效期間確認核准模型仍可部署；錯誤碼與測試限制詳見[租用戶實測結果](lab-results.md)。

發行者與資產 ID 的填法見[參數表](templates/README.md#參數表)。原則比對模型部署設定，不能用來判斷模型處理地點、第三方條款或實際出站流量；見[平台設定清單](configuration.md)。

租用戶實測中，只啟用 Audit 類別的一個帳戶顯示診斷設定合規，完全沒有診斷設定的帳戶不合規；實測原文未記載使用哪個內建定義，不能將該結果歸因於上表 `1b4d1c4e`、`55d1f543` 或其他特定定義。合規不代表各診斷類別都已啟用。詳見[租用戶實測結果](lab-results.md)。

[Modify](https://learn.microsoft.com/azure/governance/policy/concepts/effect-modify#skipped-modification) 可以改寫新建與更新請求，但在定期評估中不會改動既有資源；要修正既有資源，需要另外執行補救工作。範本本身只做稽核，不使用 Modify。公用存取的個別測試見[測試結果](lab-results.md#公用網路存取)。

## 自訂原則：建立定義

兩組檔案拆為規則與參數定義，供 `az policy definition create` 使用；建立定義不會自動指派原則。請在儲存庫根目錄執行，將 `<訂用帳戶>` 換成有權建立原則定義的目標；下列指令會建立資源，執行前須取得授權。部署前所需的最小內建角色可從 `Resource Policy Contributor` 開始確認。若使用管理群組範圍，另依 [CLI 文件](https://learn.microsoft.com/en-us/cli/azure/policy/definition#az-policy-definition-create)指定範圍。

部署 SKU 允許清單（`All`）：

```bash
az policy definition create \
  --subscription '<訂用帳戶>' \
  --name 'foundry-allowed-deployment-skus' \
  --display-name 'Foundry 模型部署 SKU 允許清單' \
  --mode All \
  --rules '@platforms/azure/policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.rules.json' \
  --params '@platforms/azure/policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.parameters.json'
```

[部署類型原則](policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/azurepolicy.json)預設接受 `Standard`、`ProvisionedManaged`，不檢查模型名稱。要加入 Data Zone 前，先核對[地點與契約](configuration.md#區域與模型怎麼選)。限制部署類型沒有擋下個別測試中的 instant access；若要控制可直接呼叫的模型，請依 [Instant access 文件](https://learn.microsoft.com/azure/foundry/concepts/instant-models)及[模型路由原則文件](https://learn.microsoft.com/azure/foundry/how-to/model-router-policy#govern-auto)另外設定。

停用 Foundry 公用存取（`Indexed`）：

```bash
az policy definition create \
  --subscription '<訂用帳戶>' \
  --name 'foundry-disable-public-network' \
  --display-name 'Foundry 停用公用網路存取' \
  --mode Indexed \
  --rules '@platforms/azure/policyDefinitions/Foundry/Network/DisablePublicNetwork/azurepolicy.rules.json' \
  --params '@platforms/azure/policyDefinitions/Foundry/Network/DisablePublicNetwork/azurepolicy.parameters.json'
```

完整原則、Portal 建立步驟與 CLI 指令分別見[部署 SKU 允許清單](policyDefinitions/Foundry/Deployment/AllowedDeploymentSkus/README.md)及[停用公用網路存取](policyDefinitions/Foundry/Network/DisablePublicNetwork/README.md)。規則與參數 JSON 由 `tools/build.py` 從完整的 `azurepolicy.json` 產生。

## Agent 與限制

核准或禁止工具、hosted agent 出站政策為 Preview，建議先 Audit。工具原則不檢查 hosted agent 程式碼，也不評估 Copilot harness 的 prompt agent；runtime 阻擋需另設 `toolControls`。`approvedToolTypes`、`approvedMcpEndpoints`、`approvedMcpConnectors` 預設空白，會使帶工具的 agent 全部不合規；`deniedToolTypes`、`deniedMcpEndpoints`、`deniedMcpConnectors` 預設空白，則不會命中封鎖。核准 `mcp` 類型可能放行所有 MCP 工具。

範本若指派中度機敏原則組，區域與周邊服務規則會檢查整個訂用帳戶內適用的資源，不只 Foundry。改回 `assign*=false` 不會刪除指派；停止稽核請依[回復步驟](user-guide.md#回復)操作。

Policy 無法取代[機關自己的管控](configuration.md#兩級都要由機關自己處理的事項)。若由 Audit 改為 Deny、Modify 或 DeployIfNotExists，先在測試範圍核對影響；Modify 和 DeployIfNotExists [需要配置指派的受控識別和權限](https://learn.microsoft.com/en-us/azure/governance/policy/how-to/remediate-resources)。

## 來源

- [Azure/azure-policy 內建原則目錄](https://github.com/Azure/azure-policy/tree/master/built-in-policies)
- [Foundry Tools 內建原則索引](https://learn.microsoft.com/en-us/azure/ai-services/policy-reference)
- [模型部署原則](https://learn.microsoft.com/en-us/azure/foundry/how-to/model-deployment-policy)
- [建立自訂原則](https://learn.microsoft.com/en-us/azure/governance/policy/tutorials/create-custom-policy-definition)
- [Azure Policy 豁免](https://learn.microsoft.com/en-us/azure/governance/policy/concepts/exemption-structure)
- [Hosted agent 出站原則](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/govern-hosted-agent-egress-azure-policy)
