using assembly 'C:\Projects\PowerShell\FlexCel.dll'
using namespace FlexCel.Report

$templateFile = "$PSScriptRoot\Labels.xlsx"
$resultFile = "$PSScriptRoot\Result.xlsx"


$dt = [System.Data.DataTable]::new()
[void] $dt.Columns.Add('Row', [int])
[void] $dt.Columns.Add('TextData', [string])
[void] $dt.Columns.Add('Price', [double])

[void] $dt.Rows.Add(1, 'Ценник 1', 100.25)
[void] $dt.Rows.Add(1, 'Ценник 2', 200)
[void] $dt.Rows.Add(1, 'Ценник 3', 100)
[void] $dt.Rows.Add(2, 'Ценник 4', 100.10)
[void] $dt.Rows.Add(2, 'Ценник 5', 300)

$fReport = [FlexCelReport]::new()
$fReport.AddTable('Data', $dt)


if (Test-Path $resultFile) {
  Remove-Item $resultFile
}

$fReport.Run($templateFile, $resultFile)

if (Test-Path $resultFile) {
  Invoke-Item $resultFile
}