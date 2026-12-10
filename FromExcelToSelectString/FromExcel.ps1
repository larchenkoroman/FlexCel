using assembly FlexCel
using namespace FlexCel.Core
using namespace FlexCel.XlsAdapter
$EL = [Environment]::NewLine

function SetRowValues { param ([XlsFile] $xl, [int] $row, [Object[]] $fields)
  foreach($fld in $fields) {
    if($fld.'type' -eq 'date') {
      $fld.'value' = [FlxDateTime]::FromOADate($xl.GetCellValue($row, $fld.'col'), $false)
    }
    else {
      $fld.'value' = $xl.GetCellValue($row, $fld.'col')
    }
  }
}

function FirstRow { param ([Object[]] $fields)
  $str = 'select '
  foreach($fld in $fields) {
    if($fld.'type' -eq 'date') {
      $val = ($fld.'value').ToString('yyyyMMdd')
      $name = $fld.'name'
      $str += "'$val' as $name,"
    } 
    elseif ($fld.'type' -eq 'number') {
      $val = ($fld.'value')
      $name = $fld.'name'
      $str += "$val as $name,"
    }
    elseif ($fld.'type' -eq 'str') {
      $val = ($fld.'value')
      $name = $fld.'name'
      $str += "N'$val' as $name,"
    }
  }
  return $str.SubString(0, $str.Length -1) + $EL
}

function NextRow { param ([Object[]] $fields)
  $str = 'union all select '
  foreach($fld in $fields) {
    if($fld.'type' -eq 'date') {
      $val = ($fld.'value').ToString('yyyyMMdd')
      $str += "'$val',"
    } 
    elseif ($fld.'type' -eq 'number') {
      $val = ($fld.'value')
      $str += "$val,"
    }
    elseif ($fld.'type' -eq 'str') {
      $val = ($fld.'value')
      $str += "N'$val',"
    }
  }
  return $str.SubString(0, $str.Length -1) + $EL
}

$xls = [XlsFile]::new(1, [TExcelFileFormat]::v2016, $false);
$xls.Open("$PSScriptRoot\test.xlsx")

$JsonParams = @'
{
  "fields": [
    {"name": "ID",   "col": 1, "value": "", "type": "number"},
    {"name": "Date", "col": 2, "value": "", "type": "date"},
    {"name": "Text", "col": 3, "value": "", "type": "str"}
  ],
  "start_row": 2
}
'@
$InParams = $JsonParams | ConvertFrom-Json
$fields = $InParams.'fields'
$startRow = $InParams.'start_row'

SetRowValues $xls $startRow $fields
$sql = FirstRow $fields
foreach ($row in ($startRow + 1) .. $xls.RowCount) {
  SetRowValues $xls $row $fields
  $sql += (NextRow $fields)
}

$sql
$sql | Set-Clipboard
