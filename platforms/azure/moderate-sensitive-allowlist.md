# 中度機敏允許清單

Azure OpenAI 提供 `Standard` 和區域型預留容量 `ProvisionedManaged`，可讓提示與回應在機關選定的 Azure 地理區處理。範本預設日本東部；機關核准在美國處理資料後，也可從[美國支援區域](#美國支援區域)選擇。符合這份清單，只代表通過對應的 Azure Policy 稽核；資料分級、儲存與處理地點、契約和佐證仍須由機關確認。[中度機敏操作指南](user-guide.md#中度機敏)

查詢日期：2026-12-25。部署前請再查 Microsoft Learn，並自行確認訂用帳戶的[配額與區域容量][quota]。

| 項目 | 預設值 | 白話說明 |
| --- | --- | --- |
| 資源區域 `allowedLocations` | `japaneast`（日本東部） | 檢查資源建在哪裡，不檢查模型的處理地點；提示與回應在哪裡處理，由部署類型決定。 |
| 模型發行者 `allowedPublishers` | `Microsoft`、`OpenAI`、`microsoft`、`openai` | 依模型卡上的名稱填寫，包含大小寫。預設未另外核准個別模型的資產 ID。 |
| 模型部署類型 | `Standard`、`ProvisionedManaged` | `Standard` 是區域型按用量計費；`ProvisionedManaged` 是區域型預留容量。兩種類型的提示與回應都在指定的 Azure 地理區處理。[部署類型][deployment-types] |

以下列出 Microsoft Learn 區域表勾選支援的基礎模型版本，排除已退役與退役時程中列為預覽的版本。「能否新部署」依[生命週期][retirement]與[退役時程][schedule]填寫，部署前可用[模型清單指令][model-list]查詢最新狀態：

- **可以**：正式版（GA）。
- **可，宜規劃更新**：Legacy，已有更新的模型，被淘汰前仍可新部署。
- **限既有客戶**：Deprecated，只有曾部署過同版本的訂用帳戶可新建部署。

## 日本東部有哪些模型

### Standard

來源：[Standard/Regional 區域表][standard-apac]。

| 模型 | 版本 | 能否新部署 | 退役日期 |
| --- | --- | --- | --- |
| `gpt-4o` | `2024-11-20` | 可，宜規劃更新 | 2027-04-14 |
| `gpt-4.1-mini` | `2025-04-14` | 限既有客戶 | 2027-04-14 |
| `text-embedding-3-large` | `1` | 可以 | 2028-02-09 |
| `text-embedding-3-small` | `1` | 可以 | 2028-02-09 |
| `text-embedding-ada-002` | `2` | 可以 | 2028-02-09 |

### ProvisionedManaged

來源：[Regional Provisioned Managed 區域表][provisioned-apac]。

| 模型 | 版本 | 能否新部署 | 退役日期 |
| --- | --- | --- | --- |
| `gpt-5.4` | `2026-03-05` | 可以 | 2027-09-02 |
| `gpt-5.4-mini` | `2026-03-17` | 可以 | 2027-09-21 |
| `gpt-5.2` | `2025-12-11` | 可以 | 2027-06-08 |
| `gpt-5.1` | `2025-11-13` | 可以 | 2027-07-13 |
| `gpt-5` | `2025-08-07` | 可以 | 2027-02-09 |
| `gpt-5-mini` | `2025-08-07` | 可以 | 2027-07-13 |
| `gpt-4o` | `2024-11-20` | 可，宜規劃更新 | 2027-04-14 |
| `gpt-4o` | `2024-08-06` | 限既有客戶 | 2027-04-14 |
| `gpt-4o` | `2024-05-13` | 限既有客戶 | 2027-01-14 |
| `gpt-4o-mini` | `2024-07-18` | 限既有客戶 | 2027-04-14 |
| `gpt-4.1` | `2025-04-14` | 限既有客戶 | 2027-04-14 |
| `gpt-4.1-mini` | `2025-04-14` | 限既有客戶 | 2027-04-14 |

請從仍在生命週期內的版本選擇。區域表仍列有 `o1`（`2024-12-17`）、`o3-mini`（`2025-01-31`）和 `o4-mini`（`2025-04-16`），這三個版本依[退役時程][schedule]已於 2026-11-19 退役。

## 美國支援區域

需要在美國使用區域型部署時，先取得機關核准，並確認契約載明資料的儲存與處理地點，再將核准的區域加入 `allowedLocations`。這些區域都不在範本預設清單內；提示與回應會在美國 Azure 地理區處理，屬於境外處理，且可能在該地理區內跨區域處理。[部署類型][deployment-types]

| 簡稱 | Azure 區域 | 代碼 |
| --- | --- | --- |
| 美中 | Central US | `centralus` |
| 美東 | East US | `eastus` |
| 美東 2 | East US 2 | `eastus2` |
| 美中北 | North Central US | `northcentralus` |
| 美中南 | South Central US | `southcentralus` |
| 美西 | West US | `westus` |
| 美西 3 | West US 3 | `westus3` |

### 美國 Standard

來源：[Standard/Regional（美洲）][standard-us]。「美國 7 區」指上表全部區域。

| 模型 | 版本 | 支援區域 | 能否新部署 | 退役日期 |
| --- | --- | --- | --- | --- |
| `gpt-4.1` | `2025-04-14` | 美東、美東 2、美中北、美中南、美西、美西 3 | 限既有客戶 | 2027-04-14 |
| `gpt-4.1-mini` | `2025-04-14` | 美東、美東 2、美中北、美中南、美西、美西 3 | 限既有客戶 | 2027-04-14 |
| `gpt-4o` | `2024-08-06` | 美國 7 區 | 限既有客戶 | 2027-04-14 |
| `gpt-4o` | `2024-11-20` | 美國 7 區 | 可，宜規劃更新 | 2027-04-14 |
| `gpt-4o-mini` | `2024-07-18` | 美東、美東 2、美中北、美中南、美西、美西 3 | 限既有客戶 | 2027-04-14 |
| `gpt-5.1` | `2025-11-13` | 美國 7 區 | 可以 | 2027-07-13 |
| `text-embedding-3-large` | `1` | 美東、美東 2、美西 3 | 可以 | 2028-02-09 |
| `text-embedding-3-small` | `1` | 美東、美東 2、美西 | 可以 | 2028-02-09 |
| `text-embedding-ada-002` | `1` | 美東、美中南 | 可以 | 2028-02-09 |
| `text-embedding-ada-002` | `2` | 美東、美東 2、美中北、美中南、美西、美西 3 | 可以 | 2028-02-09 |
| `tts-hd` | `001` | 美中北、美西 3 | 可以 | 2027-01-20 |
| `whisper` | `001` | 美東 2、美中北 | 可以 | 2027-02-26 |

`gpt-4o`（`2024-05-13`）的 `Standard` 已於 2026-03-31 退役；同版本的區域型預留容量使用下表的日期。其他已退役的 `Standard` 部署不會因延後的退役日期重新開放。[退役時程註腳][schedule] `tts-hd` 在[模型目錄][tts-models]仍標為 Preview；退役時程與 Azure 模型清單都列為 GA，本表依後兩者。

### 美國 ProvisionedManaged

來源：[Regional Provisioned Managed（美洲）][provisioned-us]。

| 模型 | 版本 | 支援區域 | 能否新部署 | 退役日期 |
| --- | --- | --- | --- | --- |
| `gpt-4.1` | `2025-04-14` | 美國 7 區 | 限既有客戶 | 2027-04-14 |
| `gpt-4.1-mini` | `2025-04-14` | 美東、美東 2、美中北、美中南、美西、美西 3 | 限既有客戶 | 2027-04-14 |
| `gpt-4.1-nano` | `2025-04-14` | 美東、美東 2、美中北、美中南、美西、美西 3 | 限既有客戶 | 2027-04-14 |
| `gpt-4o` | `2024-05-13` | 美國 7 區 | 限既有客戶 | 2027-01-14 |
| `gpt-4o` | `2024-08-06` | 美國 7 區 | 限既有客戶 | 2027-04-14 |
| `gpt-4o` | `2024-11-20` | 美中、美東、美東 2、美中北、美西、美西 3 | 可，宜規劃更新 | 2027-04-14 |
| `gpt-4o-mini` | `2024-07-18` | 美東、美東 2、美中北、美中南、美西、美西 3 | 限既有客戶 | 2027-04-14 |
| `gpt-5` | `2025-08-07` | 美國 7 區 | 可以 | 2027-02-09 |
| `gpt-5-mini` | `2025-08-07` | 美東 2、美西 3 | 可以 | 2027-07-13 |
| `gpt-5.1` | `2025-11-13` | 美東、美東 2、美西 3 | 可以 | 2027-07-13 |
| `gpt-5.2` | `2025-12-11` | 美西、美西 3 | 可以 | 2027-06-08 |
| `gpt-5.4` | `2026-03-05` | 美中、美西 3 | 可以 | 2027-09-02 |
| `gpt-5.4-mini` | `2026-03-17` | 美西 3 | 可以 | 2027-09-21 |
| `gpt-5.5` | `2026-04-24` | 美東 | 可以 | 2027-10-26 |
| `gpt-5.6-luna` | `2026-07-09` | 美東 2 | 可以 | 2028-01-11 |
| `gpt-5.6-sol` | `2026-07-09` | 美西 | 可以 | 2028-01-11 |
| `gpt-5.6-terra` | `2026-07-09` | 美西 | 可以 | 2028-01-11 |

## 為什麼只列 Azure OpenAI

Microsoft 也在預設的發行者清單內。上述區域的 `Standard` 與 `ProvisionedManaged` 區域表只列 Azure OpenAI；其他 Azure 直售模型在這兩種部署類型下標為無可用區域，合作夥伴與社群模型的區域表則只列 `GlobalStandard`、`DataZoneStandard`。[Azure 直售模型表][azure-models]、[合作夥伴區域表][partners]

[azure-models]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability
[standard-apac]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac#standardregional
[provisioned-apac]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac&pivots=provisioned#regional-provisioned-managed
[standard-us]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-americas#standardregional
[provisioned-us]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-americas&pivots=provisioned#regional-provisioned-managed
[partners]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-from-partners#region-availability-by-deployment-type
[deployment-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types#data-processing-locations
[quota]: https://learn.microsoft.com/en-us/azure/foundry/openai/quotas-limits#regional-quota-capacity-limits
[retirement]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirements#lifecycle-stages
[schedule]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirement-schedule#azure-openai
[model-list]: https://learn.microsoft.com/en-us/cli/azure/cognitiveservices/model#az-cognitiveservices-model-list
[tts-models]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure#text-to-speech-models-preview
