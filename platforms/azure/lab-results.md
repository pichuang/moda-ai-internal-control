# 實測：用 Azure Policy 管 Microsoft Foundry，哪些擋得住，哪些會漏

只看部署 SKU 的自訂原則，在這次測試中擋不住 Foundry 的 instant access。單次觀察中，把帳戶的 `modelAllowList` 設成空清單後，約 3 分 39 秒起取樣時 instant access 已停用；這不是固定生效時間。

以下是 2026 年 12 月 24 日到 25 日在 West US 3 測試環境的結果，全部使用假資料。除非另外標明「文件」「推論」或「預評估」，都是實測。

> **實測範圍：**這些結果驗證的是個別原則行為，不是本 repo 的一次匯入範本、initiative 或指派；這些仍未在租用戶部署。實測所用原則定義與本 repo JSON 是否相同未知，不能視為本 repo 的 JSON 已驗證。

## 重點

- **這次限制部署 SKU，擋不住 instant access。** GlobalStandard 部署被擋的同時，沒有部署的 `gpt-5-nano` 仍可呼叫，6 次全部成功。
- **空的 `modelAllowList` 能關掉 instant access，但不是立即生效。** 單次觀察中，更新請求接受後約 36 秒仍可呼叫，約 3 分 39 秒起取樣時已關閉；這不是固定生效時間。
- **兩個內建模型原則的錯誤碼和一般原則不同。** 擋下部署時回的是 HTTP 400 `InvalidResourceProperties`，不是常見的 HTTP 403 `RequestDisallowedByPolicy`。
- **Modify 原則會改寫重送的 PUT，既有帳戶要靠補救工作。** 指派後約 16 分鐘，沒有重送也沒有補救的帳戶仍是 `Enabled`。評估週期不改既有資源（文件、未測）。
- **診斷紀錄顯示合規，不代表每一類都開了。** 只開 Audit 的一個帳戶也被判合規。

## Instant access

Instant access 讓使用者不必先建立部署就能呼叫模型。

### 這次限制部署 SKU，擋不住 instant access

自訂原則只看部署的 SKU 名稱，而且只允許 `Standard`。

- GlobalStandard 部署在測試前後各送一次，都被擋下（HTTP 403）。
- 這段期間用 Responses API 呼叫沒有部署的 `gpt-5-nano`，6 次都是 HTTP 200。
- 可能的原因是 instant access 沒有建立部署，原則沒有 SKU 可以檢查（推論）。

這個結果只適用於「限制部署 SKU」，而且只測了一個專案。**文件、未測：**Microsoft Learn 說 Azure Policy 可限制 instant access 的特定模型或供應者，也可在訂用帳戶層級完全停用 instant access。這次沒有測該類原則對 instant access 的效果，不能由 SKU 原則結果推論。文件另指出 Auto（未部署的 model router）可在所有 model router 支援區域使用，不受 instant access 僅限 West US 3 的限制。

### 空清單可以關掉

| 改完後 | instant access | 一般部署 |
|---|---|---|
| 約 36 秒 | 仍可呼叫 | 正常 |
| 約 3 分 39 秒起，連續 6 次取樣 | HTTP 404 | 正常 |

把模型加回清單後，約 6 分 51 秒恢復。時間都從設定請求被接受（HTTP 202）起算。這是 1 個帳戶、1 個模型、1 輪的單次觀察，不是固定的生效時間。

**文件、未測：**Microsoft Learn 說，更新帳戶 `instant` 設定時，若省略 `routing` 或 `raiPolicyName`，這些欄位會重設；新的 `modelAllowList` 會取代舊清單，不會合併。模型路由文件在 Auto 情境說明，設定變更最多可能需 15 分鐘才傳播至所有請求；是否同樣適用於一般 instant access，文件未明寫，本次也未測。

被擋時的錯誤碼是 `deployment_disabled`，訊息是：

> The model is not permitted for instant inference by the account's Azure Policy configuration.

- 訊息提到 Azure Policy，但這次改的是帳戶設定。排查時兩邊都要看。
- Instant access 還沒就緒時，也會出現同一個錯誤碼，所以不能只看錯誤碼判斷。

## 模型部署原則

測了兩個內建原則：

| 原則 | 設定 | 結果 |
|---|---|---|
| Foundry model deployments should only use approved models | 只准 `gpt-5.1` | 擋下 `gpt-5-mini` |
| Foundry model deployments should meet eligibility requirements | 不准 Preview 模型 | 擋下 Preview 版的 `gpt-chat-latest` |

指派原則之前，兩個模型都能正常部署。指派之後都回 HTTP 400 `InvalidResourceProperties`，活動記錄的訊息寫明不符合哪一個原則指派與原因。每個內建原則各只拒絕過一次，且沒有在原則生效期間確認核准的模型仍可部署。

如果自動化流程或告警只找 `RequestDisallowedByPolicy`，會漏掉這類拒絕（推論）。

## 公用網路存取

- 自訂的 Deny 原則會擋下公用存取開啟的帳戶，停用的可以建立。
- 對既有帳戶重送 PUT 時，內建的 Modify 原則會把「開啟」改寫成「停用」，請求本身仍然成功。
- 對另一個沒有重送的帳戶執行補救工作後，公用存取改成停用。
- 指派後約 16 分鐘，沒有重送也沒有補救的對照帳戶仍是 `Enabled`。這是實測觀察。
- **文件、未測：**使用 Modify 的評估週期不會改動既有資源，而會將其標為不合規，供後續補救。這一點沒有實測。
- 把指派改成 Disabled 後，請求不再被改寫。

## 合規結果怎麼看

- **部署 SKU**：同一個自訂定義，分別建立稽核與拒絕兩個指派。稽核指派的結果是 Standard 部署合規，GlobalStandard 部署不合規。
- **診斷紀錄**：只開 Audit 類別的一個帳戶被判合規，完全沒有診斷設定的不合規。實測原文未記載使用哪個內建定義；此合規結果不代表各類別都已啟用，需要特定類別時要另外檢查。
- **客戶自控金鑰**：內建原則的預設排除清單含 `AIServices` 類型（文件）。清空排除清單後，使用平台管理金鑰的帳戶會變成不合規。用預設值時沒有出現合規結果，無法單靠掃描分辨是「被排除」還是「沒評估到」。
- **停用金鑰驗證**：已停用的帳戶顯示合規。沒有測不合規的情況。

## 還沒有答案的問題

### 診斷紀錄會不會包含提示或回應全文？

還不能下結論，**請不要解讀成「不會記錄全文」**。

- 3 次呼叫只查到 1 筆 RequestResponse 紀錄，裡面沒有可辨認的全文。
- Audit 與 AzureOpenAIRequestUsage 都沒有查到紀錄，原因不明。

查詢範圍也有限：

- 只測非串流的 Chat Completions 呼叫。
- 只查 `AzureDiagnostics` 一張資料表。
- 只查事件時間在送出前 5 分鐘到最後一次呼叫後 15 分鐘的紀錄。
- 最後一次呼叫後約 1 小時 58 分就停止查詢，更晚到的紀錄看不到。

### 其他

- **停用金鑰後，舊金鑰多久失效？** 預評估顯示，測試環境不允許開放金鑰，所以無法測。微軟文件說通常幾分鐘，也可能長達數小時（文件）。
- **公用全開的帳戶會不會被內建網路原則擋下？** 只做過預評估，結果是會擋下，沒有實際建立。

## 建議

1. 不要只靠限制部署 SKU 來管 instant access，要另外處理。
2. 不需要 instant access 時，把 `modelAllowList` 設成空清單，並實際呼叫要管的模型確認已被擋下。建議等 15 分鐘再驗證，但這只是操作建議，不是保證；模型路由文件在 Auto 情境說明，設定變更最多可能需 15 分鐘才傳播至所有請求；是否同樣適用於一般 instant access，文件未明寫，本次也未測。
3. 告警與自動化流程同時處理 HTTP 403 `RequestDisallowedByPolicy`，以及 HTTP 400 `InvalidResourceProperties` 中提到原則的訊息。
4. 指派 Modify 原則後，另外為沒有重送的既有帳戶建立補救工作。

## 適用範圍

- 每項測試只在單一區域、少數帳戶與模型上做過，時間數字是單次觀察，不是服務保證。
- Instant access 在測試時仍是 Preview，行為可能改變。
- 實測使用的原則定義是否與本 repo JSON 相同未知；本 repo 的 JSON、一次匯入範本、initiative 與指派未在租用戶部署驗證。

## 參考文件

- [Instant access](https://learn.microsoft.com/azure/foundry/concepts/instant-models)
- [模型路由原則與傳播時間](https://learn.microsoft.com/azure/foundry/how-to/model-router-policy#govern-auto)
- [模型部署原則](https://learn.microsoft.com/azure/foundry/how-to/model-deployment-policy)
- [模型路由原則](https://learn.microsoft.com/azure/foundry/how-to/model-router-policy)
- [診斷紀錄](https://learn.microsoft.com/azure/foundry/how-to/diagnostic-logging)
- [Modify 效果](https://learn.microsoft.com/azure/governance/policy/concepts/effect-modify)
- [停用金鑰驗證](https://learn.microsoft.com/azure/ai-services/disable-local-auth)
