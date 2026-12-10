using assembly 'C:\Distribs\TMS\TMS FlexCel 6.18.5.0 for .NET\FlexCel.dll'
using namespace FlexCel.Report

$templateFile = 'C:\Projects\Images.xlsx'
$resultFile = 'C:\Projects\ImgResult.xlsx'


$dt = [System.Data.DataTable]::new()
[void] $dt.Columns.Add('Row', [int])
[void] $dt.Columns.Add('Pic', [byte[]])

# [void] $dt.Rows.Add(1, [System.IO.File]::ReadAllBytes('C:\Projects\img1.jpg')  )
[void] $dt.Rows.Add(1, $null  )
[void] $dt.Rows.Add(2, [System.IO.File]::ReadAllBytes('C:\Projects\img2.jpg')  )

$fReport = [FlexCelReport]::new()
$FileData = [System.IO.File]::ReadAllBytes('C:\Projects\img3.jpg')
$fReport.SetValue('Pic', $FileData)
$fReport.AddTable('Data', $dt)


if (Test-Path $resultFile) {
  Remove-Item $resultFile
}

$fReport.Run($templateFile, $resultFile)

if (Test-Path $resultFile) {
  Invoke-Item $resultFile
}