# 中度機敏允許清單

要在日本東部使用區域型處理，可從下表選擇 Azure OpenAI 的 `Standard` 或區域型預留容量 `ProvisionedManaged`。符合這份清單，只代表通過對應的 Azure Policy 稽核；資料分級、儲存與處理地點、契約和佐證仍須由機關確認。[中度機敏操作指南](user-guide.md#中度機敏)

查詢日期：2026-12-25。部署前請再查 Microsoft Learn，並自行確認訂用帳戶的[配額與區域容量][quota]。

| 項目 | 預設值 | 白話說明 |
| --- | --- | --- |
| 資源區域 `allowedLocations` | `japaneast`（日本東部） | 檢查資源建在哪裡，不檢查模型的處理地點；提示與回應在哪裡處理，由部署類型決定。 |
| 模型發行者 `allowedPublishers` | `Microsoft`、`OpenAI`、`microsoft`、`openai` | 依模型卡上的名稱填寫，包含大小寫。預設未另外核准個別模型的資產 ID。 |
| 模型部署類型 | `Standard`、`ProvisionedManaged` | `Standard` 是區域型按用量計費；`ProvisionedManaged` 是區域型預留容量。兩種類型的提示與回應都在指定的 Azure 地理區處理。[部署類型][deployment-types] |

## 日本東部有哪些模型

下表是 Microsoft Learn 區域表中 `japaneast` 欄打勾的模型，並對照[退役時程][schedule]。全部都是 Azure OpenAI 模型。能否部署，還要看訂用帳戶的配額與容量。

「能否新部署」的意思：

- **可以**：正式版（GA）。
- **可以，但要準備換**：Legacy，已有更新的模型，被淘汰前仍可新部署。
- **限既有客戶**：Deprecated。只有曾經部署過同一版本的訂用帳戶才能再部署；新訂用帳戶請選仍開放新部署的版本。[生命週期說明][retirement]

### Standard

來源：[Standard/Regional 區域表][standard-apac]。

| 模型 | 版本 | 能否新部署 | 退役日期 |
| --- | --- | --- | --- |
| `gpt-4o` | `2024-11-20` | 可以，但要準備換 | 2027-04-14 |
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
| `gpt-4o` | `2024-11-20` | 可以，但要準備換 | 2027-04-14 |
| `gpt-4o` | `2024-08-06` | 限既有客戶 | 2027-04-14 |
| `gpt-4o` | `2024-05-13` | 限既有客戶 | 2027-01-14 |
| `gpt-4o-mini` | `2024-07-18` | 限既有客戶 | 2027-04-14 |
| `gpt-4.1` | `2025-04-14` | 限既有客戶 | 2027-04-14 |
| `gpt-4.1-mini` | `2025-04-14` | 限既有客戶 | 2027-04-14 |

請從仍在生命週期內的版本選擇。區域表仍列有 `o1`（`2024-12-17`）、`o3-mini`（`2025-01-31`）和 `o4-mini`（`2025-04-16`），這三個版本依[退役時程][schedule]已於 2026-11-19 退役。

## 為什麼沒有其他發行者的模型

| 發行者或供應方式 | 查詢結果 |
| --- | --- |
| Microsoft | 在兩級預設的發行者清單內，但上述兩張表的日本東部欄沒有列出符合這兩種部署類型的 Microsoft 發行模型。 |
| Azure OpenAI 以外的 Azure 直售模型 | 區域表在這兩種部署類型下，所有地區都寫 Not available。[Azure 直售模型表][azure-models] |
| 合作夥伴與社群模型 | Microsoft Learn 的[合作夥伴區域表][partners]只列 `GlobalStandard` 和 `DataZoneStandard`，不符合中度機敏的兩種預設部署類型。 |
| Anthropic | 已從預設的發行者清單移除。Claude 未在日本東部提供；支援的 `GlobalStandard` 和部分型號的美國 `DataZoneStandard` 都不符合中度機敏的部署類型檢查。[Claude 區域表][partners]、[Claude 部署類型][claude-types] |

所以照預設值，中度機敏實際能選的只有上面兩張表的 Azure OpenAI 模型。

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

若機關核准在美國處理提示與回應，可從 [Standard/Regional（美洲）][standard-us]或 [Regional Provisioned Managed（美洲）][provisioned-us]選擇模型與版本。上述美國區域都不在預設允許清單，須先納入機關核准的區域再部署。

[azure-models]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability
[standard-apac]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac#standardregional
[provisioned-apac]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-apac#regional-provisioned-managed
[standard-us]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-americas#standardregional
[provisioned-us]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure-region-availability?tabs=az-americas#regional-provisioned-managed
[partners]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-from-partners#region-availability-by-deployment-type
[claude-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/claude-models#deployment-types-and-regions
[deployment-types]: https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/deployment-types#data-processing-locations
[quota]: https://learn.microsoft.com/en-us/azure/foundry/openai/quotas-limits#regional-quota-capacity-limits
[retirement]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirements#lifecycle-stages
[schedule]: https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirement-schedule#azure-openai
