# 人工智慧應用內控參考

依[數位發展部範本][moda]確認資料分級後，可用 Microsoft Foundry 選擇適合的模型部署類型，並用 Azure Policy 稽核資源區域、模型和存取設定。

| 你的資料 | 怎麼做 |
| --- | --- |
| **非機敏**：不屬於中度或高度機敏，例如未列機密等級且可對外提供或公開的資料 | 可以使用開放環境，產出由人確認。[看非機敏步驟](platforms/azure/user-guide.md#非機敏) |
| **中度機敏**：一般個資、一般公務機密、依法應保密或涉及業務的機敏資訊 | 只能用封閉式環境，或機關可控之開放環境。[看中度機敏步驟](platforms/azure/user-guide.md#中度機敏) |
| **高度機敏**：例如國家機密中的極機密與機密，或病歷等特種個資 | 只能用封閉式環境，不適用本專案的步驟。 |

分級依據是[範本第六點與第八點][moda]。機關內部分級若與範本不同，仍須依資料內容判斷；一般個資或業務機敏資訊屬中度機敏。

本專案是非官方參考，未經法律審查。Azure 檢查全部通過，也不代表機關已符合範本；契約、分級和人工覆核仍要由機關完成。

## 開啟 Azure 檢查

[![部署至 Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Fpichuang%2Fmoda-ai-internal-control%2Fmain%2Fplatforms%2Fazure%2Ftemplates%2Fazuredeploy.json)

依[操作步驟](platforms/azure/user-guide.md#開啟檢查)匯入 Azure Policy 定義，再將對應資料等級的開關設為 `true`，就能在入口網站查看稽核結果。預設只匯入定義；啟用後也只稽核，不會阻擋部署、修改工作負載設定或建立 Foundry 資源。

最常調整的兩個預設值：

| 參數 | 預設值 | 意思 |
| --- | --- | --- |
| `allowedLocations` | `japaneast`（日本東部） | 兩級共用的資源區域檢查；只檢查資源位置，不限制模型的處理地點 |
| `allowedPublishers` | `Microsoft`、`OpenAI`、`microsoft`、`openai` | 檢查模型的發行者是否在核准清單 |

可用的模型依資料分級查[非機敏允許清單](platforms/azure/non-sensitive-allowlist.md)或[中度機敏允許清單](platforms/azure/moderate-sensitive-allowlist.md)，兩份都含日本東部與美國區域。需要區域型處理時，選擇 `Standard` 或區域型預留容量 `ProvisionedManaged`，並確認處理地點及配額。清單的起始值仍須由機關核准。詳見[區域與模型怎麼選](platforms/azure/configuration.md#區域與模型怎麼選)與[參數表](platforms/azure/templates/README.md#參數表)。

## 其他文件

- [範本分析](docs/template-analysis.md)：範本對資料、環境和治理的要求。
- [非機敏允許清單](platforms/azure/non-sensitive-allowlist.md)：日本東部與美國 7 區的模型、部署類型和退役日期。
- [中度機敏允許清單](platforms/azure/moderate-sensitive-allowlist.md)：日本東部與美國 7 區的區域型模型版本和退役日期。
- [Foundry 設定清單](platforms/azure/configuration.md)：區域、模型，以及要由人確認的事。
- [Azure Policy 說明](platforms/azure/policy.md)：每條原則的用途與限制，給維護者看。
- [測試紀錄](platforms/azure/lab-results.md)：個別原則的測試方法與結果。
- [維護指南](AGENTS.md)：修改、重建和 fork 後要改的地方。

[moda]: https://www-api.moda.gov.tw/File/Get/moda/zh-tw/ZV5AKaZ9MUP4uWr
