using assembly FlexCel
using namespace FlexCel.Core
using namespace FlexCel.XlsAdapter

function SetRowValues { param ([XlsFile] $xl, [int] $row, [Object[]] $fields)
  foreach($fld in $fields) {
    $value = $xl.GetCellValue($row, $fld.'col')
    $type = $value.GetType().Name
   
   if($fld.'type' -eq 'date' -and $type -eq 'String') {
      $fld.'value' = [DateTime]::Parse($value) #[DateTime]::ParseExact($value, 'dd.MM.yyyy', $null)
    }
    elseif($fld.'type' -eq 'date' -and $type -eq 'Double') {
      $fld.'value' = [FlxDateTime]::FromOADate($value, $false)
    }
    else {
      $fld.'value' = $value
    }
  }
}

function GetRow { param ([Object[]] $fields, [bool] $IsFirst)
  $str = 'select '
  $cnt = 1
  foreach($fld in $fields) {
    $str += switch ($fld.'type') {
              'date'   { "'{0}'"  -f ($fld.'value').ToString('yyyyMMdd'); break }
              'number' { "{0}"    -f $fld.'value'; break }
              'str'    { "N'{0}'" -f $fld.'value' }
            }
    if($IsFirst) { 
      $str += ' as ' + $fld.'name'
    }
    if($cnt++ -lt $fields.Length) {
      $str += ','
    }
  }
  return $str + "`n"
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
$sql = GetRow $fields $true
foreach ($row in ($startRow + 1)..$xls.RowCount) {
  SetRowValues $xls $row $fields
  $sql += (GetRow $fields $false)
}

$sql
$sql | Set-Clipboard
