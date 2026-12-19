$ResultFile = 'C:\Projects\PowerShell\Result.xlsx'
$SqlLocalDB = 'Server=(localdb)\MSSQLLocalDB;Database=TestDB2;Integrated Security=true;'


function RunReport {
  param([FlexCelReport] $report, [string] $template)

  if (Test-Path $ResultFile) {
    Remove-Item $ResultFile
  }

  $report.Run($template, $ResultFile)

  if (Test-Path $ResultFile) {
    Invoke-Item $ResultFile
  }
}
