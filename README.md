# 人工智慧應用內控參考

協助政府機關依[數位發展部範本][moda]使用 AI：先看資料屬於哪一級，再照步驟設定 Microsoft Foundry，並用 Azure Policy 檢查設定。

| 你的資料 | 怎麼做 |
| --- | --- |
| **低度機敏**（對應範本的「非機敏」）：不屬於中度或高度機敏，例如未列機密等級且可對外提供或公開的資料 | 可以使用開放環境，產出由人確認。[看低度機敏步驟](platforms/azure/user-guide.md#低度機敏非機敏) |
| **中度機敏**：一般個資、一般公務機密、依法應保密或涉及業務的機敏資訊 | 只能用封閉式環境，或機關可控之開放環境。[看中度機敏步驟](platforms/azure/user-guide.md#中度機敏) |
| **高度機敏**：例如國家機密中的極機密與機密，或病歷等特種個資 | 只能用封閉式環境，不適用本專案的步驟。 |

分級依據是[範本第六點與第八點][moda]。機關內部稱為「低度機敏」的資料，若含有一般個資或業務機敏資訊，仍屬中度機敏。

本專案是非官方參考，未經法律審查。Azure 檢查全部通過，也不代表機關已符合範本；契約、分級和人工覆核仍要由機關完成。

## 開啟 Azure 檢查

[![部署至 Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Fpichuang%2Fmoda-ai-internal-control%2Fmain%2Fplatforms%2Fazure%2Ftemplates%2Fazuredeploy.json)

先看[操作步驟](platforms/azure/user-guide.md#開啟檢查)再按。範本會建立或更新 Azure Policy 定義；啟用檢查後只回報合規結果，不會阻擋工作負載部署、修改工作負載設定或建立 Foundry。預設只匯入定義，要把資料等級對應的開關設為 `true` 才會開始檢查。

最常調整的兩個預設值：

| 參數 | 預設值 | 意思 |
| --- | --- | --- |
| `allowedLocations` | `japaneast`（日本東部） | 兩級共用的資源區域檢查；只檢查資源位置，不限制模型的處理地點 |
| `allowedPublishers` | `Microsoft`、`OpenAI`、`microsoft`、`openai` | 檢查模型的發行者是否在核准清單 |

這是範本的起始值，不代表機關已核准。台灣北部未列在 Microsoft 公開的 Foundry 專案與模型區域表。發行者清單預設不含 Anthropic：Claude 未在日本東部提供，部署類型也不符合中度機敏預設檢查。詳見[區域與模型怎麼選](platforms/azure/configuration.md#區域與模型怎麼選)與[參數表](platforms/azure/templates/README.md#參數表)。

## 其他文件

- [範本分析](docs/template-analysis.md)：範本對資料、環境和治理的要求。
- [中度機敏允許清單](platforms/azure/moderate-sensitive-allowlist.md)：預設的區域、發行者、部署類型，以及日本東部可用的區域型模型版本。
- [Foundry 設定清單](platforms/azure/configuration.md)：區域、模型，以及要由人確認的事。
- [Azure Policy 說明](platforms/azure/policy.md)：每條原則的用途與限制，給維護者看。
- [測試紀錄](platforms/azure/lab-results.md)：個別原則的測試方法與結果。
- [維護指南](AGENTS.md)：修改、重建和 fork 後要改的地方。

[moda]: https://www-api.moda.gov.tw/File/Get/moda/zh-tw/ZV5AKaZ9MUP4uWr
