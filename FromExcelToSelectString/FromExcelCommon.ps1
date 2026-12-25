using assembly FlexCel
using namespace FlexCel.Core
using namespace FlexCel.XlsAdapter

function SetRowValues([XlsFile] $xl, [int] $row, [Object[]] $fields) {
  foreach($fld in $fields) {
    $value = $xl.GetCellValue($row, $fld.col)
    if     ($fld.type -ne 'date') { $fld.value = $value }
    elseif ($value -is [Double])  { $fld.value = [FlxDateTime]::FromOADate($value, $false) }
    elseif ($value -is [String])  { $fld.value = [DateTime]::Parse($value) }
  }
}

function GetRow([Object[]] $fields, [switch] [bool] $IsFirstRow) {
  -join @(
           if($IsFirstRow) {'select ' } else { 'union all select ' }
           
           for($i = 0; $i -lt $fields.Length; $i++) {
             switch ($fields[$i].type) {
               'date'   { "cast('{0:yyyyMMdd}' as datetime)" -f $fields[$i].value; break }
               'number' { '{0}'                              -f $fields[$i].value; break }
               'str'    { "N'{0}'"                           -f $fields[$i].value }
             }
             if($IsFirstRow) { ' as [{0}]' -f $fields[$i].name }
             if($i -lt ($fields.Length - 1)) { ',' }
           }
         )
}

function SelectFromExcel([HashTable] $cnf) {
  if([System.IO.File]::Exists($cnf.filename)) {
    $sb       = [System.Text.StringBuilder]::new(100000)
    $xls      = [XlsFile]::new();
    $startRow = $cnf.startRow
    $flds     = $cnf.fields
    foreach($f in $flds) { $f.value = $null }
  
    $xls.Open($cnf.filename)
    SetRowValues $xls $startRow $flds
    [void] $sb.AppendLine((GetRow $flds -IsFirstRow))
    foreach ($row in ($startRow + 1)..$xls.RowCount) {
      SetRowValues $xls $row $flds
      [void] $sb.AppendLine((GetRow $flds))
    }
    $sb.ToString()
  }
  else { Write-Host 'File not found', $cnf.filename}
}
