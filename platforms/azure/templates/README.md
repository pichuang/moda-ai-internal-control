# 訂用帳戶匯入範本

`azuredeploy.bicep` 會讀取 `policyDefinitions/`、`policySetDefinitions/` 與 `policyAssignments/` 下的來源檔案，建立 2 個自訂原則及 2 個 initiative。執行 `python3 platforms/azure/tools/build.py` 會從完整自訂定義產生 CLI 匯入檔，並以 `az bicep build` 產生 `azuredeploy.json`。

Portal 與 CLI 部署步驟、指派範圍、權限及清理說明請見[專案首頁](../../../README.md#一次匯入原則)。
