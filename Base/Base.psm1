function GetConnectionStrings {
  return @{
           SqlServerTest = 'Server=192.168.?.?;Database=AutoSales;User Id=username;Password=password;Encrypt=False;'
           SqlCmdTest = '-S 192.168.?.? -d AutoSales -U username -P password'
          }  
}

function GetPath {
  return @{
           Base       = 'C:\Team_A\AutoSales'
           Bin        = 'C:\Team_A\AutoSales\Bin'
           TestBuilds = '\\str-data.aamajor.local\DevFile\TestBuilds'
           RarQuoted  = '"C:\Program Files\WinRAR\rar.exe"'
          }  
}
