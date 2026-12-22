using assembly FlexCel
using namespace FlexCel.Core
using namespace FlexCel.XlsAdapter

function AddDataRow([int] $row) {
  [System.Data.DataRow] $dr = $dt.NewRow();
  foreach($fld in $fields) {
    $value = $xls.GetCellValue($row, $fld.col)
    if     ($fld.type -ne 'date') { $dr[$fld.name] = $value }
    elseif ($value -is [Double])  { $dr[$fld.name] = [FlxDateTime]::FromOADate($value, $false) }
    elseif ($value -is [String])  { $dr[$fld.name] = [DateTime]::Parse($value) }
  }
  $dt.Rows.Add($dr);
}

$file = 'test.xlsx'
$startRow = 2
$fields = @{name = 'ID';   col = 1; type = 'number'; dbtype = [int]},
          @{name = 'Date'; col = 2; type = 'date';   dbtype = [DateTime]},
          @{name = 'Text'; col = 3; type = 'str';    dbtype = [string]}

$xls = [XlsFile]::new();
$xls.Open("$PSScriptRoot\$file")
$dt = [System.Data.DataTable]::new()

foreach($fld in $fields) { 
  [void] $dt.Columns.Add($fld.name, $fld.dbtype)
}

foreach ($row in $startRow..$xls.RowCount) {
  AddDataRow $row
}

[string] ($dt.Rows[882]['ID'], $dt.Rows[882]['Date'], $dt.Rows[882]['Text'])

# $bulk = [SqlBulkCopy]::new($connString, [SqlBulkCopyOptions]::TableLock)
# $bulk.DestinationTableName = '...'
# $bulk.BatchSize = 10000
# bulk.ColumnMappings.Add("Sku", "Sku");#необязательно

# $bulk.WriteToServer($dt)
# $bulk.Dispose()
