# 中度機敏允許清單

這份清單說明本專案的中度機敏 Azure Policy **預設查哪些設定**。符合清單只代表通過這幾項稽核；資料分級、儲存與處理地點、契約和佐證仍須由機關確認。[中度機敏操作指南](user-guide.md#中度機敏)

查詢日期：2026-12-25。部署前請再查 Microsoft Learn，並自行確認訂用帳戶的[配額與區域容量][quota]。

| 項目 | 預設值 | 白話說明 |
| --- | --- | --- |
| 資源區域 `allowedLocations` | `japaneast`（日本東部） | 檢查適用的 Azure 資源是否在日本東部。這個欄位不檢查模型的處理地點。 |
| 模型發行者 `allowedPublishers` | `Microsoft`、`OpenAI`、`microsoft`、`openai` | 依模型卡上的名稱填寫，包含大小寫。預設未另外核准個別模型的資產 ID。 |
| 模型部署類型 | `Standard`、`ProvisionedManaged` | `Standard` 是區域型按用量計費；`ProvisionedManaged` 是區域型預留容量。兩種類型的提示與回應都在指定的 Azure 地理區處理。[部署類型][deployment-types] |

## 日本東部有哪些模型

只列 Microsoft Learn 對應部署類型的 **Asia Pacific** 表中，`japaneast` 欄打勾的模型與版本。這些列都屬於 Azure OpenAI，只代表區域表列為支援；實際能否建立部署，仍須確認模型的[生命週期][retirement]、配額及容量。

### Standard

來源：[Standard/Regional 區域表][standard-apac]。

| 模型 | 版本 |
| --- | --- |
| `gpt-4.1-mini` | `2025-04-14` |
| `gpt-4o` | `2024-11-20` |
| `text-embedding-3-large` | `1` |
| `text-embedding-3-small` | `1` |
| `text-embedding-ada-002` | `2` |

### ProvisionedManaged

來源：[Regional Provisioned Managed 區域表][provisioned-apac]。

| 模型 | 版本 |
| --- | --- |
| `gpt-4.1` | `2025-04-14` |
| `gpt-4.1-mini` | `2025-04-14` |
| `gpt-4o` | `2024-05-13`、`2024-08-06`、`2024-11-20` |
| `gpt-4o-mini` | `2024-07-18` |
| `gpt-5` | `2025-08-07` |
| `gpt-5-mini` | `2025-08-07` |
| `gpt-5.1` | `2025-11-13` |
| `gpt-5.2` | `2025-12-11` |
| `gpt-5.4` | `2026-03-05` |
| `gpt-5.4-mini` | `2026-03-17` |
| `o1` | `2024-12-17` |
| `o3-mini` | `2025-01-31` |
| `o4-mini` | `2025-04-16` |

## 為什麼沒有其他發行者的模型

| 發行者或供應方式 | 查詢結果 |
| --- | --- |
| Microsoft | 在兩級預設的發行者清單內，但上述兩張表的日本東部欄沒有列出符合這兩種部署類型的 Microsoft 發行模型。 |
| 由 Azure 銷售但非 OpenAI 的模型 | Azure 直售模型區域表只在 Azure OpenAI 分類列出 `Standard` 與 `ProvisionedManaged`，未列其他發行者使用這兩種區域型部署。[Azure 直售模型表][azure-models] |
| 合作夥伴與社群模型 | Microsoft Learn 的[合作夥伴區域表][partners]只列 `GlobalStandard` 和 `DataZoneStandard`，不符合中度機敏的兩種預設部署類型。 |
| Anthropic | 已從預設的發行者清單移除。Claude 未在日本東部提供；支援的 `GlobalStandard` 和部分型號的美國 `DataZoneStandard` 都不符合中度機敏的部署類型檢查。[Claude 區域表][partners]、[Claude 部署類型][claude-types] |

## 參考：美國支援區域

在 Microsoft Learn 的 **Americas** 兩張表中，下列 7 個美國區域的 `Standard` 和 `ProvisionedManaged` 各至少有一個模型版本打勾；不代表每個模型都能部署在每一區。

| 區域 | 代碼 |
| --- | --- |
| Central US | `centralus` |
| East US | `eastus` |
| East US 2 | `eastus2` |
| North Central US | `northcentralus` |
| South Central US | `southcentralus` |
| West US | `westus` |
| West US 3 | `westus3` |

這些區域都不在預設允許清單。若選用上述區域型部署，提示與回應會在美國的 Azure 地理區處理；機關須先核准處理地點並調整區域清單。個別模型與版本見 [Standard/Regional（美洲）][standard-us]、[Regional Provisioned Managed（美洲）][provisioned-us]。

[azure-models]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability
[standard-apac]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac#standardregional
[provisioned-apac]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac#regional-provisioned-managed
[standard-us]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-americas#standardregional
[provisioned-us]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-americas#regional-provisioned-managed
[partners]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-from-partners#region-availability-by-deployment-type
[claude-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/claude-models#deployment-types-and-regions
[deployment-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types#data-processing-locations
[quota]: https://learn.microsoft.com/en-us/azure/foundry/openai/quotas-limits#regional-quota-capacity-limits
[retirement]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirement-schedule
