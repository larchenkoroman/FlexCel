$EL       = [Environment]::NewLine
$sqlcmd   = (GetConnectionStrings).SqlCmdTest
$basePath = (GetPath).Base
$tfsPath  = '{0}\DB\*.*' -f $basePath

Write-Host 'Обновление TFS', $tfsPath
Write-Host ('-' * 80)
Invoke-Expression ('tf get {0} /overwrite /recursive /noprompt' -f $tfsPath)
Write-Host ('=' * 80)

$text = @'

'@

Write-Host 'Накатка скриптов'
Write-Host ('-' * 80)
$files = $text.Split($EL).foreach('Trim').where({ $_ })
foreach ($f in $files) {
  Write-Host $f
  Invoke-Expression ('{0} "{1}\{2}"' -f $sqlcmd, $basePath, $f)
  Write-Host ('-' * 80)
}
Write-Host 'done'