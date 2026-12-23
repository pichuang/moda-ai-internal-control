# 資料分級原則指派

各資料類別的 `azurepolicyassignment.json` 保存指派顯示名稱及範圍設定。訂用帳戶範本只有在 `assignNonSensitive` 或 `assignModerateSensitive` 設為 `true` 時才建立對應指派；兩者預設皆為 `false`。

範本不建立受控識別、remediation 或角色指派。若修改原則效果以使用 Modify 或 DeployIfNotExists，須先設計指派身分、位置及所需角色。將參數改回 `false` 不會移除先前建立的指派。
