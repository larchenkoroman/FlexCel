using assembly FlexCel
using namespace FlexCel.Report
using namespace System.Data
using namespace System.Data.SqlClient
Set-Location $PSScriptRoot
. ..\common.ps1

$JsonParams = @'
{
  "datasets": [
    {
      "query": "select *
                  from (values
                     (N'Иванов', 10, cast(1 as bit))
                    ,(N'Петров', 20, 1)
                    ,(N'Сидоров', 15, 0)
                  ) as t(Name, OrderSum, IsVip)

               select N'второй набор данных в том же запросе' as title
              ",
      "names": ["Customer", "Second"]
    },
    {
      "query": "select N'третий набор данных в отдельном запросе' as Title",
      "names": ["Third"]
    }
  ],
  "variables": "select cast('20260131' as date) as MyDate"
}
'@

$InParams = $JsonParams | ConvertFrom-Json

$datasets = $InParams.'datasets'
$variables = $InParams.'variables'

$fReport = [FlexCelReport]::new($true)


#Загрузка датасетов если есть
if($datasets) {
  $DTS = [DataSet]::new()
  foreach ($ds in $datasets) {
    $con = [SqlConnection]::new($SqlLocalDB)
    $con.Open()
    $cmd = [SqlCommand]::new($ds.'query', $con)
    $rdr = $cmd.ExecuteReader()
    $DTS.Load($rdr, [LoadOption]::Upsert, [string[]] $ds.'names')
    $rdr.Dispose()
    $cmd.Dispose()
    $con.Dispose()
  }
  $fReport.AddTable($DTS)
}

# Загрузка переменных если есть
if ($variables) {
  $con = [SqlConnection]::new($SqlLocalDB)
  $con.Open()
  $cmd = [SqlCommand]::new($variables, $con)
  $rdr = $cmd.ExecuteReader()
  if ($rdr.Read()) {
    for ($i = 0; $i -lt $rdr.FieldCount; $i++) {
      $fReport.SetValue($rdr.GetName($i), $rdr.GetValue($i))
    }
  }
  $rdr.Dispose()
  $cmd.Dispose()
  $con.Dispose()
}

RunReport $fReport "$PSScriptRoot\Customer.xlsx"