using assembly FlexCel
using namespace FlexCel.Report
Set-Location $PSScriptRoot
. ..\common.ps1

$dt = [System.Data.DataTable]::new($true)
[void] $dt.Columns.Add('Row', [int])
[void] $dt.Columns.Add('Pic', [byte[]])
[void] $dt.Columns.Add('IsPicEmpty', [bool], 'Pic is null')

[void] $dt.Rows.Add(1, [System.IO.File]::ReadAllBytes("$PSScriptRoot\number-1.png"))
[void] $dt.Rows.Add(2, $null  )
[void] $dt.Rows.Add(3, [System.IO.File]::ReadAllBytes("$PSScriptRoot\number-3.png"))

$fReport = [FlexCelReport]::new()
$FileData = [System.IO.File]::ReadAllBytes("$PSScriptRoot\number-2.png")
$fReport.SetValue('Pic', $FileData)
$fReport.AddTable('Data', $dt)

RunReport $fReport "$PSScriptRoot\Images.xlsx"
