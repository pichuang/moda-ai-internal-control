# 非機敏允許清單

非機敏資料可依處理地點、用量與延遲需求選擇 Foundry 的部署類型。這份清單列出日本東部與美國 7 區中，符合範本預設發行者、且不是預覽版的模型。[非機敏原則組][initiative]稽核資源區域、發行者或模型 ID，以及是否使用預覽版模型，**不檢查部署類型，也不阻擋部署**；金鑰驗證與診斷設定另見操作指南。機關仍須核准實際使用的服務與資料處理範圍。[非機敏操作指南](user-guide.md#非機敏)

| 項目 | 範本預設 |
| --- | --- |
| 資源區域 `allowedLocations` | `japaneast`（日本東部）；只稽核資源位置 |
| 核准發行者 `allowedPublishers` | `Microsoft`、`OpenAI`、`microsoft`、`openai` |
| 個別核准的模型 ID `allowedAssetIds` | 空清單；發行者或模型 ID 符合一項就通過核准模型檢查 |

查詢日期：2026-12-25。美國各區均不在預設清單內。選用前先取得機關對**境外處理**地點與範圍的核准，再將核准的資源區域加入 `allowedLocations`。建立資源的區域不等於資料處理地點；部署前也要確認訂用帳戶的[配額與區域容量][quota]。

## 怎麼讀表

先決定資料可以在哪裡處理，再看對應的欄位：

1. 要留在指定的 Azure 地理區，看「區域型」；可以在同一個資料區內處理，看「Data Zone」；機關核准可跨國處理，看「Global」。
2. 在欄位裡找付費方式：「標準」是按用量計費，「預留」是保留固定容量，「批次」適合不需即時回應的大量工作，以 24 小時內完成為目標。
3. 確認冒號後面有你要用的區域，再看能否新部署與退役日期。

例如 `gpt-5.4` 的區域型欄寫「預留：日東、美中、美西 3」，表示可在日本東部、美中與美西 3 建立 `ProvisionedManaged` 部署，沒有區域型的按用量計費。

三種付費方式對應的 SKU（部署時填寫的類型代碼）如下：

| 表格欄位 | 標準 | 預留 | 批次 | 提示與回應處理範圍 |
| --- | --- | --- | --- | --- |
| 區域型 | `Standard` | `ProvisionedManaged` | — | 指定的 Azure 地理區，可能在該地理區內跨區域處理 |
| Global | `GlobalStandard` | `GlobalProvisionedManaged` | `GlobalBatch` | 可跨地理區，在模型有部署的任何 Azure 區域處理 |
| Data Zone | `DataZoneStandard` | `DataZoneProvisionedManaged` | `DataZoneBatch` | 限指定資料區。美國資料區限美國；亞太資料區涵蓋多個國家或地區，不限日本 |

來源：[部署類型與處理地點][deployment-types]。「全區」指日本東部加上美國 7 區，共 8 區；「全區除美中」是扣掉美中後的 7 區，「美國除美中」是扣掉美中後的 6 個美國區域，其他寫法依此類推。`—` 代表這些區域沒有該類型的支援項目。下列美國 7 區是[可建立 Foundry 專案][foundry-regions]的 Azure 公用雲區域。

| 簡稱 | Azure 區域 | 代碼 |
| --- | --- | --- |
| 日東 | Japan East | `japaneast` |
| 美中 | Central US | `centralus` |
| 美東 | East US | `eastus` |
| 美東 2 | East US 2 | `eastus2` |
| 美中北 | North Central US | `northcentralus` |
| 美中南 | South Central US | `southcentralus` |
| 美西 | West US | `westus` |
| 美西 3 | West US 3 | `westus3` |

「能否新部署」的意思如下。[生命週期說明][retirement]

- **可以**：正式版（GA）。
- **可，宜規劃更新**：Legacy，已有更新的模型，被淘汰前仍可新部署。
- **限既有客戶**：Deprecated，只有曾部署過同版本的訂用帳戶可新建部署。

區域依 Microsoft Learn 區域表，生命週期與退役日期依[退役時程][schedule]。退役時程沒有列出該版本時，改用 Azure 模型清單的資料，並在日期後加上 **※**。已退役和預覽版的版本都不列入。部署前可在 [Azure Cloud Shell][cloud-shell] 查詢最新狀態；把區域和模型名稱換成你要用的，`Status` 顯示 `Preview` 就是預覽版：[模型清單指令][model-list]

```bash
az cognitiveservices model list --location japaneast \
  --query "[?kind=='AIServices' && model.name=='gpt-5.4'].{version:model.version, status:model.lifecycleStatus, retirement:model.deprecation.inference}" \
  --output table
```

## Azure OpenAI：語言與程式碼模型

| 模型 | 版本 | 區域型 | Global（可跨國） | Data Zone（資料區內） | 能否新部署 | 退役日期 |
| --- | --- | --- | --- | --- | --- | --- |
| `gpt-4.1` | `2025-04-14` | 標準：美國除美中；預留：全區 | 標準／預留／批次：全區 | 標準／批次：美國 7 區；預留：美國除美中 | 限既有客戶 | 2027-04-14 |
| `gpt-4.1-mini` | `2025-04-14` | 標準／預留：全區除美中 | 標準／預留／批次：全區 | 標準／批次：美國 7 區；預留：美國除美中 | 限既有客戶 | 2027-04-14 |
| `gpt-4.1-nano` | `2025-04-14` | 預留：美國除美中 | 標準／預留／批次：全區 | 標準／批次：美國 7 區；預留：美國除美中 | 限既有客戶 | 2027-04-14 |
| `gpt-4o` | `2024-05-13` | 預留：全區 | 標準／預留／批次：全區 | 標準：美國 7 區；預留：美國除美中 | 限既有客戶 | 2027-01-14 |
| `gpt-4o` | `2024-08-06` | 標準：美國 7 區；預留：全區 | 標準／預留／批次：全區 | 標準／批次：美國 7 區；預留：美國除美中 | 限既有客戶 | 2027-04-14 |
| `gpt-4o` | `2024-11-20` | 標準：全區；預留：全區除美中南 | 標準／預留／批次：全區 | 標準／批次：美國 7 區；預留：美國除美中 | 可，宜規劃更新 | 2027-04-14 |
| `gpt-4o-mini` | `2024-07-18` | 標準：美國除美中；預留：全區除美中 | 標準／預留／批次：全區 | 標準／批次：美國 7 區；預留：美國除美中 | 限既有客戶 | 2027-04-14 |
| `gpt-5` | `2025-08-07` | 預留：全區 | 標準／預留／批次：全區 | 標準／批次：美國 7 區；預留：美國除美中 | 可以 | 2027-02-09 |
| `gpt-5-codex` | `2025-09-15` | — | 標準：全區 | — | 可以 | 2027-03-17 |
| `gpt-5-mini` | `2025-08-07` | 預留：日東、美東 2、美西 3 | 標準／預留：全區 | 標準：美國 7 區；預留：美國除美中 | 可以 | 2027-07-13 |
| `gpt-5-nano` | `2025-08-07` | — | 標準：全區 | 標準：美國 7 區 | 可以 | 2027-02-09 |
| `gpt-5-pro` | `2025-10-06` | — | 標準：全區 | — | 可以 | 2027-04-07 |
| `gpt-5.1` | `2025-11-13` | 標準：美國 7 區；預留：日東、美東、美東 2、美西 3 | 標準／預留／批次：全區 | 標準／預留／批次：美國 7 區 | 可以 | 2027-07-13 |
| `gpt-5.1-codex` | `2025-11-13` | — | 標準／預留：全區 | 預留：美國 7 區 | 可以 | 2027-05-15 |
| `gpt-5.1-codex-max` | `2025-12-04` | — | 標準：全區 | — | 可以 | 2027-05-18 |
| `gpt-5.1-codex-mini` | `2025-11-13` | — | 標準：全區 | — | 可以 | 2027-05-15 |
| `gpt-5.2` | `2025-12-11` | 預留：日東、美西、美西 3 | 標準／預留：全區 | 標準／預留：全區 | 可以 | 2027-06-08 |
| `gpt-5.2-codex` | `2026-01-14` | — | 標準／預留：全區 | — | 可以 | 2027-07-13 |
| `gpt-5.3-codex` | `2026-02-24` | — | 標準／預留：全區 | 標準：全區 | 可以 | 2027-08-24 |
| `gpt-5.4` | `2026-03-05` | 預留：日東、美中、美西 3 | 標準／預留／批次：全區 | 標準：全區；預留／批次：美國 7 區 | 可以 | 2027-09-02 |
| `gpt-5.4-mini` | `2026-03-17` | 預留：日東、美西 3 | 標準／預留／批次：全區 | 標準：全區；預留／批次：美國 7 區 | 可以 | 2027-09-21 |
| `gpt-5.4-nano` | `2026-03-17` | — | 標準：全區 | 標準：美國 7 區 | 可以 | 2027-09-21 |
| `gpt-5.4-pro` | `2026-03-05` | — | 標準：全區 | — | 可以 | 2027-09-07 |
| `gpt-5.5` | `2026-04-24` | 預留：美東 | 標準／預留：全區 | 標準／預留：美國 7 區 | 可以 | 2027-10-26 |
| `gpt-5.6-luna` | `2026-07-09` | 預留：美東 2 | 標準／預留：全區 | 標準／預留：美國 7 區 | 可以 | 2028-01-11 |
| `gpt-5.6-sol` | `2026-07-09` | 預留：美西 | 標準：全區；預留：美中、美中北、美中南、美西、美西 3 | 標準／預留：全區 | 可以 | 2028-01-11 |
| `gpt-5.6-terra` | `2026-07-09` | 預留：美西 | 標準／預留：全區 | 標準／預留：美國 7 區 | 可以 | 2028-01-11 |
| `gpt-6-astra` | `2026-09-03` | — | 標準／預留：全區 | 標準／預留：美國 7 區 | 可以 | 2028-01-11 |
| `gpt-6-luna` | `2026-09-22` | — | 標準／預留：全區 | 標準：全區；預留：美國 7 區 | 可以 | 2028-03-11 |
| `gpt-6-sol` | `2026-09-22` | — | 標準／預留：全區 | 標準／預留：美國 7 區 | 可以 | 2028-03-11 |
| `gpt-6.1-sol` | `2026-09-29` | — | 標準／預留：全區 | 標準：全區；預留：美國 7 區 | 可以 | 2028-03-11 |
| `gpt-6.1-terra` | `2026-10-26` | — | 標準：全區除美東 2 | 標準：全區除美東 2 | 可以 | 2027-10-26 |
| `gpt-6.2-astra` | `2026-11-17` | — | 標準／預留：全區除美東 2 | 標準：全區除美東 2 | 可以 | 2027-11-17 ※ |
| `gpt-6.2-sol` | `2026-11-17` | — | 標準／預留：全區除美東 2 | 標準：全區除美東 2 | 可以 | 2027-11-17 ※ |
| `gpt-6.3-astra` | `2026-12-11` | — | 標準／預留：全區 | 標準：全區；預留：美國 7 區 | 可以 | 2027-12-11 ※ |

`gpt-4o`（`2024-05-13`）的 `Standard` 已於 2026-03-31 退役；上表日期適用於其所列仍有效的部署類型。其他已退役的 `Standard` 部署不會因延後的退役日期重新開放。[退役時程註腳][schedule]

## Azure OpenAI：語音、影像與嵌入模型

| 模型 | 版本 | 區域型 | Global（可跨國） | Data Zone（資料區內） | 能否新部署 | 退役日期 |
| --- | --- | --- | --- | --- | --- | --- |
| `gpt-4o-mini-transcribe` | `2025-03-20` | — | 標準：美中、美東 2、美西 3 | — | 可以 | 2027-01-20 |
| `gpt-4o-mini-transcribe` | `2025-12-15` | — | 標準：美中、美東 2、美西 3 | — | 可以 | 2027-06-15 |
| `gpt-4o-mini-tts` | `2025-12-15` | — | 標準：美東 2 | — | 可以 | 2027-06-15 |
| `gpt-4o-transcribe` | `2025-03-20` | — | 標準：美中、美東 2、美西 3 | 標準：美中、美東 2 | 可以 | 2027-02-26 |
| `gpt-4o-transcribe-diarize` | `2025-10-15` | — | 標準：美中、美東 2、美西 3 | — | 可以 | 2027-04-15 |
| `gpt-audio` | `2025-08-28` | — | 標準：美中、美東 2 | — | 可以 | 2027-03-02 |
| `gpt-audio-1.5` | `2026-02-23` | — | 標準：美中、美東 2 | — | 可以 | 2027-08-24 |
| `gpt-audio-mini` | `2025-10-06` | — | 標準：美中、美東 2 | — | 可以 | 2027-04-06 |
| `gpt-audio-mini` | `2025-12-15` | — | 標準：美中、美東 2 | — | 可以 | 2027-06-15 |
| `gpt-image-1-mini` | `2025-10-06` | — | 標準：美東 2、美西 3 | — | 可以 | 2027-03-01 |
| `gpt-image-1.5` | `2025-12-16` | — | 標準：美東 2、美西 3 | 標準：美東 2、美西 3 | 可以 | 2027-03-01 |
| `gpt-image-2` | `2026-04-21` | — | 標準：美東 2、美西 3 | — | 可以 | 2027-03-01 |
| `gpt-image-2.5-flare` | `2026-09-08` | — | 標準：美東 2、美西 3 | — | 可以 | 2027-09-08 ※ |
| `gpt-image-2.5-sunburst` | `2026-09-08` | — | 標準：美東 2、美西 3 | — | 可以 | 2027-09-08 ※ |
| `gpt-image-2.6-flare` | `2026-11-04` | — | 標準：美東 2、美西 3 | — | 可以 | 2027-11-04 |
| `gpt-image-2.6-sunburst` | `2026-11-04` | — | 標準：美東 2、美西 3 | — | 可以 | 2027-11-04 |
| `gpt-live-1` | `2026-09-10` | — | 標準：美中、美東 2、美西 3 | 標準：美中、美東 2、美西 3 | 可以 | 2027-09-10 ※ |
| `gpt-live-transcribe` | `2026-07-28` | — | 標準：美中、美東 2、美西 3 | 標準：美中、美東 2、美西 3 | 可以 | 2028-02-01 |
| `gpt-realtime` | `2025-08-28` | — | 標準：美中、美東 2、美西 3 | — | 可以 | 2027-03-02 |
| `gpt-realtime-1.5` | `2026-02-23` | — | 標準：美中、美東 2、美西 3 | 標準：美中、美東 2 | 可以 | 2027-08-24 ※ |
| `gpt-realtime-2.1` | `2026-07-07` | — | 標準：美中、美東 2、美西 3 | 標準：美中、美東 2 | 可以 | 2027-07-31 ※ |
| `gpt-realtime-2.1-mini` | `2026-07-07` | — | 標準：美中、美東 2、美西 3 | — | 可以 | 2027-07-31 ※ |
| `gpt-realtime-mini` | `2025-10-06` | — | 標準：美中、美東 2、美西 3 | — | 可以 | 2027-04-06 |
| `gpt-realtime-mini` | `2025-12-15` | — | 標準：美中、美東 2、美西 3 | — | 可以 | 2027-06-15 |
| `gpt-realtime-translate` | `2026-05-06` | — | 標準：美中、美東 2、美西 3 | 標準：美中、美東 2、美西 3 | 可以 | 2027-11-09 |
| `gpt-realtime-whisper` | `2026-05-06` | — | 標準：美中、美東 2、美西 3 | — | 可以 | 2027-11-09 |
| `gpt-transcribe` | `2026-07-28` | — | 標準：美中、美東 2、美西 3 | 標準：美中、美東 2、美西 3 | 可以 | 2028-02-01 |
| `text-embedding-3-large` | `1` | 標準：日東、美東、美東 2、美西 3 | 標準：全區 | 標準：全區 | 可以 | 2028-02-09 |
| `text-embedding-3-small` | `1` | 標準：日東、美東、美東 2、美西 | 標準：全區 | 標準：全區 | 可以 | 2028-02-09 |
| `text-embedding-ada-002` | `1` | 標準：美東、美中南 | — | — | 可以 | 2028-02-09 |
| `text-embedding-ada-002` | `2` | 標準：全區除美中 | 標準：全區 | 標準：全區 | 可以 | 2028-02-09 |
| `tts-hd` | `001` | 標準：美中北、美西 3 | — | — | 可以 | 2027-01-20 |
| `whisper` | `001` | 標準：美東 2、美中北 | — | — | 可以 | 2027-02-26 |

`gpt-image-2.5-flare` 與 `gpt-image-2.5-sunburst` 在區域表和 Azure 模型清單的版本都是 `2026-09-08`，退役時程則列為 `2026-09-09`，本表採用前者。

`tts-hd`、`gpt-4o-transcribe`、`gpt-4o-transcribe-diarize` 和 `gpt-4o-mini-transcribe` 在[模型目錄][audio-models]仍標為 Preview；退役時程與 Azure 模型清單都列為 GA，本表依後兩者。

## Microsoft 模型

| 模型 | 版本 | 區域型 | Global（可跨國） | Data Zone（資料區內） | 能否新部署 | 退役日期 |
| --- | --- | --- | --- | --- | --- | --- |
| `MAI-Image-2.6` | `2026-07-31` | — | 標準：美東、美西 | — | 可以 | 2027-05-01 |
| `MAI-Image-2.6-Flash` | `2026-07-31` | — | 標準：美東、美西 | — | 可以 | 2027-05-01 |
| `Microsoft-Decision-1.1` | `1` | — | 標準：全區 | 標準：全區 | 可以 | 未公布 |
| `Phi-4` | `2` 至 `7` | — | 標準：全區 | — | 可以 | 2027-01-17 ※ |
| `Phi-4-mini-instruct` | `1` | — | 標準：全區 | — | 可以 | 2027-01-17 ※ |
| `Phi-4-mini-reasoning` | `1` | — | 標準：全區 | — | 可以 | 2027-01-17 ※ |
| `Phi-4-multimodal-instruct` | `1` | — | 標準：全區 | — | 可以 | 2027-01-17 ※ |
| `Phi-4-reasoning` | `1` | — | 標準：全區 | — | 可以 | 2027-01-17 ※ |
| `model-router` | `2025-11-18` | — | 標準：全區 | 標準：全區 | 可以 | 2027-05-20 |

兩個 `MAI-Image-2.6` 型號在[模型目錄][microsoft-models]仍標為 Preview；退役時程與 Azure 模型清單都列為 GA，本表依後兩者。Phi 的日期也見[合作夥伴退役時程][partner-retirement]。

使用 `model-router` 時，部署中納入的每個模型都要通過核准模型檢查。請只選核准的模型，或把其他發行者納入機關核准清單。[模型原則][model-policy]

## 其他發行者的模型

Foundry 也提供其他發行者的模型，但不在範本的預設發行者清單，使用時會被列為不符合。機關核准後，把發行者加入 `allowedPublishers`，或把模型加入 `allowedAssetIds`，再查[直售模型區域表][standard-apac]與[合作夥伴區域表][partners]。[參數說明](templates/README.md#參數表)

## 微調部署

`DeveloperTier` 專供微調後的模型評估，非機敏原則組不稽核此部署類型。部署 24 小時後自動刪除，不保證資料留在特定地理區，也沒有 SLA。[Developer 部署類型][developer] 上表是基礎模型；若要部署微調後的模型，請另查[微調支援的模型與區域][fine-tuning]及[微調模型退役時程][fine-tuned-retirement]。

## Microsoft Learn 來源

- Standard 類型：[日本東部所在的 Asia Pacific 表][standard-apac]、[美國所在的 Americas 表][standard-us]。
- Provisioned 類型：[Asia Pacific 表][provisioned-apac]、[Americas 表][provisioned-us]。
- Batch 類型：[Asia Pacific 表][batch-apac]、[Americas 表][batch-us]。
- [合作夥伴與社群模型區域表][partners]、[Azure 直售模型目錄][catalog]。

[foundry-regions]: https://learn.microsoft.com/en-us/azure/foundry/reference/region-support#foundry-projects
[cloud-shell]: https://learn.microsoft.com/en-us/azure/cloud-shell/get-started/ephemeral
[model-list]: https://learn.microsoft.com/en-us/cli/azure/cognitiveservices/model#az-cognitiveservices-model-list
[model-policy]: https://learn.microsoft.com/en-us/azure/foundry/how-to/model-deployment-policy
[initiative]: policySetDefinitions/DataClassification/NonSensitive/azurepolicyset.json
[deployment-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types#deployment-type-comparison
[quota]: https://learn.microsoft.com/en-us/azure/foundry/openai/quotas-limits#regional-quota-capacity-limits
[retirement]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirements#lifecycle-stages
[schedule]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirement-schedule#foundry-models-sold-by-azure
[partner-retirement]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirement-schedule#microsoft-1
[fine-tuned-retirement]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirement-schedule#fine-tuned-models
[developer]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types#developer-for-fine-tuned-models
[catalog]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure
[audio-models]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure#audio-api
[microsoft-models]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure#microsoft-models-sold-by-azure
[fine-tuning]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure#fine-tuning-models
[standard-apac]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac&pivots=standard
[standard-us]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-americas&pivots=standard
[provisioned-apac]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac&pivots=provisioned
[provisioned-us]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-americas&pivots=provisioned
[batch-apac]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac&pivots=batch
[batch-us]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-americas&pivots=batch
[partners]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-from-partners#region-availability-by-deployment-type
