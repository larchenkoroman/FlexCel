using assembly FlexCel
using namespace FlexCel.Core
using namespace FlexCel.XlsAdapter

function Get-Row { 
  param ($row)
  return $xls.GetCellValue($row, 1),
         [FlxDateTime]::FromOADate($xls.GetCellValue($row, 2), $false).ToString('yyyyMMdd'),
         $xls.GetCellValue($row, 3)
}

$xls = [XlsFile]::new(1, [TExcelFileFormat]::v2016, $false);
$srcFilePath = "$PSScriptRoot\test.xlsx"
$xls.Open($srcFilePath)
$startRow = 2

$ID, $Date, $Text = Get-Row $startRow
$sql = "select $ID as ID, '$Date' as [Date], '$Text' as [Text]"

for ($row = $startRow + 1; $row -le $xls.RowCount; $row++) {
  $ID, $Date, $Text = Get-Row $row
  $sql += "`nunion all select $ID, '$Date', '$Text'"
}

$sql
$sql | Set-Clipboard
