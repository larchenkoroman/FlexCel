using assembly FlexCel
using namespace FlexCel.Core
using namespace FlexCel.XlsAdapter

function GetExcelDate {
  param ([int] $row, [int] $col)
  return [FlxDateTime]::FromOADate($xls.GetCellValue($row, 2), $false)
}

function Get-Row { 
  param ($row)
  return $xls.GetCellValue($row, 1),
         (GetExcelDate $row 2).ToString('yyyyMMdd'),
         $xls.GetCellValue($row, 3)
}

$xls = [XlsFile]::new(1, [TExcelFileFormat]::v2016, $false);
$xls.Open("$PSScriptRoot\test.xlsx")
$startRow = 2

$ID, $Date, $Text = Get-Row $startRow
$sql = "select $ID as ID, '$Date' as [Date], '$Text' as [Text]"

foreach ($row in ($startRow + 1) .. $xls.RowCount) {
  $ID, $Date, $Text = Get-Row $row
  $sql += "`nunion all select $ID, '$Date', '$Text'"
}

$sql
$sql | Set-Clipboard
