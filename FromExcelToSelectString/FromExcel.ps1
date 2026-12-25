. "$PSScriptRoot\FromExcelCommon.ps1"

#возможные значения для type -- number, date, str
$config = @{
  filename = 'C:\Projects\PowerShell\FlexCel\FromExcelToSelectString\test.xlsx'
  fields   = @{name = 'ID';   col = 1; type = 'number'},
             @{name = 'Date'; col = 2; type = 'date'  },
             @{name = 'Text'; col = 3; type = 'str'   }
  startRow = 2
}

(SelectFromExcel $config) | Set-Clipboard
Write-Host 'Sql string was copied to clipboard'
