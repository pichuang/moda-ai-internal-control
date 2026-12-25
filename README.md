# 人工智慧應用內控參考

先由機關確認資料分級，再選擇對應的操作指南。**套用 Azure Policy 只會檢查部分設定，不代表機關已符合內控要求。**本專案是非官方實作參考，未經法律審查，不能取代法規、契約或機關規範。分級與使用環境以[數位發展部範本第六至八點][moda]為準。

| 你的資料 | 從這裡開始 |
| --- | --- |
| 低度機敏，且機關已確認符合範本的「非機敏」定義 | [低度機敏／非機敏操作指南](platforms/azure/user-guide.md#低度機敏非機敏)。可使用開放環境；仍須依機關規範選用服務、保護資料與覆核產出。 |
| 中度機敏，例如一般個資、一般公務機密 | [中度機敏操作指南](platforms/azure/user-guide.md#中度機敏)。先確認封閉式環境，或查明服務與契約能否滿足機關可控之開放環境的條件。 |
| 高度機敏、分級不明，或依法不得交給 AI | 不走這兩條路徑。高度機敏只能用封閉式環境；分級不明先請權責單位判定；依法禁止的資料不可交給 AI。 |

「低度機敏」是本文方便查找的說法；[數位發展部範本][moda]只有「非機敏」、「中度機敏」及「高度機敏」。機關自訂的低度機敏不會自動等於非機敏。

## 一次匯入原則

[![部署至 Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Fpichuang%2Fmoda-ai-internal-control%2Fmain%2Fplatforms%2Fazure%2Ftemplates%2Fazuredeploy.json)

[訂用帳戶範本](platforms/azure/templates/azuredeploy.bicep)會建立 2 個自訂原則及 2 組原則（Azure 稱為 initiative）。**兩組預設都不指派**。開啟任一組會稽核整個訂用帳戶；不會阻擋部署、修正資源或建立 Foundry 服務。部署前先看[權限及步驟](platforms/azure/user-guide.md#共同準備)。

中度機敏的資源區域預設為 `taiwannorth`、`japaneast`、`japanwest`；兩組模型發行者預設為 `microsoft`、`openai`、`anthropic`。這是[範本參數](platforms/azure/templates/README.md#參數表)，不是機關核准清單。使用前先核對[區域、資料處理及模型條款](platforms/azure/configuration.md#區域與模型怎麼選)。

## 參考資料

- [範本分析](docs/template-analysis.md)：分級、使用環境與治理要求。
- [平台設定清單](platforms/azure/configuration.md)：環境、資料處理及人工管控。
- [Azure Policy 策略與自訂原則](platforms/azure/policy.md)：原則定義、效果與限制。
- [個別原則的測試紀錄](platforms/azure/lab-results.md)：測試方法及結果。
- [維護與延伸指南](AGENTS.md)：來源檔、重建方式與 fork 後的修改。

[moda]: https://www-api.moda.gov.tw/File/Get/moda/zh-tw/ZV5AKaZ9MUP4uWr
