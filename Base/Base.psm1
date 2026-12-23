function GetConnectionStrings {
  return @{
           SqlServerTest = 'Server=192.168.?.?;Database=AutoSales;User Id=username;Password=password;Encrypt=False;'
           SqlCmdTest = '-S 192.168.?.? -d AutoSales -U username -P password'
          }  
}