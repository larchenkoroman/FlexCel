$EL       = [Environment]::NewLine
$sqlcmd   =  (GetConnectionStrings).SqlCmdTest
$basePath = (GetPath).DB

Write-Host "Обновление TFS $basePath\DB\*.*"
Write-Host ('-' * 80)
Invoke-Expression "tf get $basePath\DB\*.* /overwrite /recursive /noprompt"
Write-Host ('=' * 80)

$text = @'
DB\Farm\Article\Article.UnloadPriceList.sql
'@

Write-Host 'Накатка скриптов'
Write-Host ('-' * 80)
$files = $text.Split($EL).where({ $_.Trim() })
foreach ($f in $files) {
  Write-Host $f
  Invoke-Expression "$sqlcmd ""$basePath\$f"""
  Write-Host ('-' * 80)
}
Write-Host 'done'