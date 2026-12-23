# 資料分級 initiative

- `NonSensitive/azurepolicyset.json` 是非機敏資料的內建原則集合。
- `ModerateSensitive/azurepolicyset.json` 是中度機敏資料的內建原則集合，另含兩個訂用帳戶範圍自訂原則。

兩份 initiative 只引用內建原則 ID，不複製內建原則定義。中度機敏檔中的自訂定義 ID 標記由訂用帳戶範本替換；不可直接匯入此 initiative JSON，須經訂用帳戶範本建立並取代標記。指派預設關閉，需明確開啟。
