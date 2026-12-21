using namespace System.Collections.Generic
using namespace System.IO

#########################################
function TextToDfm { param ([string] $s)
  $SQ = '#' + [int][char]"'"
  if(-not $s) { $s = Read-Host -Prompt 'Введите текст' }

  $s = $s.Replace("'", [char]0)
  $s = $s -replace "[^а-яА-ЯёЁ\0\n\r\t]+", "'`$0'"

  [regex]$rx = '[а-яА-ЯёЁ\n\r\t]'
  $res = -join @(foreach($c in [char[]] $s) {
                   if ($rx.IsMatch($c))   { '#' + [int][char] $c }
                   elseif($c -eq [char]0) { $SQ }
                   else                   { $c }
                 })
  
  $res | Set-Clipboard
  return $res
}
#########################################
function DfmToText { param ([string] $s)
  if(-not $s) { $s = Read-Host -Prompt 'Введите текст' }
  
  $IsRus = $s[0] -ne "'"
  [string[]] $parts = $s.Split("'").where({$_})
  $res = -join @(foreach($p in $parts) {
                   if($IsRus) { -join $p.Split('#').where({$_}).foreach({[char][int] $_}) }
                   else       { $p }
                   $IsRus = -not $IsRus
                 })
  return $res
}
######################################
function FileToHexString { param ([string] $fileName, [switch] $IsLowCase)
  if ([File]::Exists($fileName)) {
    $fileData = [File]::ReadAllBytes($fileName)
    if($fileData) {
      $res = [BitConverter]::ToString($fileData).Replace('-', '')
      if($IsLowCase) {
        $res = $res.ToLower()
      }
      $res | Set-Clipboard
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

  if ([File]::Exists($tempArchiveFile)) {
    New-Item -ItemType Directory -Force -Path $destPath | Out-Null
    Remove-Item -Path "$destPath\*.*"
    Write-Host "`nMove file to $destPath"
    [void] [File]::Move($tempArchiveFile, $destArchiveFile)
    Write-Host 'done'
  }  
}
