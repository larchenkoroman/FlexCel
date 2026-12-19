using namespace System.Collections.Generic

#########################################
function GetConnectionStrings {
  return @{
           SqlServerTest = 'Server=192.168.2.42;Database=AutoSales;User Id=larchenko_ri;Password=123;Encrypt=False;'
           SqlCmdTest = '-S 192.168.2.42 -d AutoSales -U larchenko_ri -P 123'
          }  
}
#########################################
function TextToDfm {
  $SQ = '#' + [int][char]"'"
  [regex]$rx = '[а-яА-ЯёЁ]'

  $s = Read-Host -Prompt 'Введите текст'
  $s = $s -replace "'", [char]0
  $s = $s -replace "[^а-яА-ЯёЁ\0]+", "'`$0'"
  [Object[]] $arr = [char[]] $s
  
  foreach($i in 0..($arr.Length - 1)) {
    if($rx.IsMatch($arr[$i])) {
      $arr[$i] = '#' + [int][char] $arr[$i]
    }
    elseif($arr[$i] -eq [char]0) {
      $arr[$i] = $SQ
    }
  }
  ($res = $arr -join '') | Set-Clipboard
  return $res
}
#########################################
function DfmToText {
  $s = Read-Host -Prompt 'Введите текст'
  $s = $s -replace "'([^'а-яА-ЯёЁ]+)'", "`$1"

  [regex]$rx = '#\d{1,4}'
  $res = $rx.Replace($s, {
    param($match) 
    return [char][int] $match.Value.Substring(1)
  })
  return $res
}
######################################
function FileToHexString { param ($fileName)
  if (Test-Path $fileName) {
    $fileData = [System.IO.File]::ReadAllBytes($fileName)
    if($fileData) {
      [System.BitConverter]::ToString($fileData).Replace('-', '') | Set-Clipboard
      Write-Host 'Hex string was copied to clipboard'
    }
  }
  else {
    Write-Host "file '$fileName' not found"
  }
}
######################################
function MakeVersion {
  param(
    [Parameter(Position=0, Mandatory=$true)]         [string]   $TaskNumber,
    [Parameter(ValueFromRemainingArguments = $true)] [string[]] $dlls
  )  
  $rarPath    = '"C:\Program Files\WinRAR\rar.exe"'
  $sourcePath = 'C:\Team_A\AutoSales\Bin'
  $destPath   = "\\str-data.aamajor.local\DevFile\TestBuilds\$TaskNumber"
  
  $arcFileName     = "$TaskNumber_{0:dd.MM.yyyy_HH_mm}.rar" -f [DateTime]::Now
  $destArchiveFile = "$destPath\$arcFileName"
  $tempArchiveFile = "$ENV:TEMP\$arcFileName"

  $mainfiles = 'MajorStudio.exe MajorStudioCore.bpl MajorStudioCx.bpl MajorStudioLib.bpl MfPackX318.bpl'
  $files = [List[string]]::new(10)
  $files.AddRange($mainfiles.Split())
  
  if($dlls) {
    switch ($dlls) {
      'farm' {$files.Add('mjs_farm.dll'); continue}
      'rst'  {$files.Add('mjs_rst.dll'); continue}
      'hr'   {$files.Add('mjs_hr.dll'); continue}
      'crm'  {$files.Add('mjs_crm.dll')}
    }
  } else {
    $files.Add('mjs_farm.dll') #если ничего не указать, то по умолчанию добавляем farm
  }

  $filesStr = [string] ([string[]] $files).foreach({"""$sourcePath\$_"""})
  cmd /c "$rarPath a -ep ""$tempArchiveFile"" $filesStr"

  if (Test-Path $tempArchiveFile) {
    New-Item -ItemType Directory -Force -Path $destPath | Out-Null
    Remove-Item -Path "$destPath\*.*"    
    Write-Host "`nMove file to $destPath"
    Move-Item $tempArchiveFile $destArchiveFile
    Write-Host 'done'
  }  
}
