using assembly FlexCel
using namespace FlexCel.Report
Set-Location $PSScriptRoot
. ..\common.ps1

$dt = [System.Data.DataTable]::new()
[void] $dt.Columns.Add('Row', [int])
[void] $dt.Columns.Add('TextData', [string])
[void] $dt.Columns.Add('Price', [double])

[void] $dt.Rows.Add(1, 'Ценник 1', 100.25)
[void] $dt.Rows.Add(1, 'Ценник 2', 200)
[void] $dt.Rows.Add(1, 'Ценник 3', 100)
[void] $dt.Rows.Add(2, 'Ценник 4', 100.10)
[void] $dt.Rows.Add(2, 'Ценник 5', 300)

$fReport = [FlexCelReport]::new($true)
$fReport.AddTable('Data', $dt)

RunReport $fReport "$PSScriptRoot\Labels.xlsx"
