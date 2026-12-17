using assembly FlexCel
using namespace FlexCel.Core
using namespace FlexCel.XlsAdapter

function SetRowValues { param ([XlsFile] $xl, [int] $row, [Object[]] $fields)
  foreach($fld in $fields) {
    $value = $xl.GetCellValue($row, $fld.col)
    if     ($fld.type -ne 'date') { $fld.value = $value }
    elseif ($value -is [Double])  { $fld.value = [FlxDateTime]::FromOADate($value, $false) }
    elseif ($value -is [String])  { $fld.value = [DateTime]::Parse($value) }
  }
}

function GetRow { param ([Object[]] $fields, [switch] [bool] $WithAliases)
  $str = 'select '
  $cnt = 1
  foreach($fld in $fields) {
    $str += switch ($fld.type) {
              'date'   { "cast('{0:yyyyMMdd}' as datetime)" -f $fld.value; break }
              'number' { "{0}"                              -f $fld.value; break }
              'str'    { "N'{0}'"                           -f $fld.value }
            }
    if($WithAliases) { $str += ' as ' + $fld.name }
    if($cnt++ -lt $fields.Length) { $str += ',' }
  }
  return $str
}

$flds = @{name = 'ID';   col = 1; value = $null; type = 'number'},
        @{name = 'Date'; col = 2; value = $null; type = 'date'},
        @{name = 'Text'; col = 3; value = $null; type = 'str'}

$xls = [XlsFile]::new();
$xls.Open("$PSScriptRoot\test.xlsx")
$startRow = 2
$sb = [System.Text.StringBuilder]::new(50000)

SetRowValues $xls $startRow $flds
[void] $sb.AppendLine((GetRow $flds -WithAliases))
foreach ($row in ($startRow + 1)..$xls.RowCount) {
  SetRowValues $xls $row $flds
  [void] $sb.AppendLine((GetRow $flds))
}
($sql = $sb.ToString()) | Set-Clipboard
$sql
