using namespace System.Collections.Generic
using namespace System.IO
$EL = [Environment]::NewLine
#########################################
function ql { $args }
function IsEmpty([string] $s) { [string]::IsNullOrWhiteSpace($s) }
function IsNotEmpty([string] $s) { -not [string]::IsNullOrWhiteSpace($s) }
#########################################
function TextToDfm([string] $s) {
  $SQ = '#' + [int][char]"'"
  if(IsEmpty $s) { $s = $input[0] }
  if(IsEmpty $s) { $s = Read-Host 'Введите текст' }
  if(IsNotEmpty $s) {
    $s = $s.Replace("'", [char]0)
    $s = $s -replace '[^а-яА-ЯёЁ\0\n\r\t]+', "'`$0'"

    [regex]$rx = '[а-яА-ЯёЁ\n\r\t]'
    $res = -join @(foreach($c in [char[]] $s) {
                     if ($rx.IsMatch($c))   { '#' + [int][char] $c }
                     elseif($c -eq [char]0) { $SQ }
                     else                   { $c }
                   })
    
    $res | Set-Clipboard
  }
  $res
}
#########################################
function DfmToText([string] $s) {
  if(IsEmpty $s) { $s = $input[0] }
  if(IsEmpty $s) { $s = Read-Host 'Введите текст' }
  if(IsNotEmpty $s) {
    $IsNeedConvert = $s[0] -ne "'"
    [string[]] $parts = $s.Split("'").where({$_})
    $res = -join @(foreach($p in $parts) {
                     if($IsNeedConvert) {
                       -join $p.Split('#').where({$_}).foreach({[char][int] $_})
                     }
                     else { $p }
                     $IsNeedConvert = -not $IsNeedConvert
                   })
  }
  $res
}
######################################
function FileToHexString([string] $fileName, [switch] $IsLowCase) {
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
    [Parameter(Position = 0, Mandatory = $true)]     [string]   $TaskNumber,
    [Parameter(ValueFromRemainingArguments = $true)] [string[]] $dlls
  )  
  $rarPath  = (GetPath).RarQuoted
  $binPath  = (GetPath).Bin
  $destPath = '{0}\{1}' -f (GetPath).TestBuilds, $TaskNumber

  $arcFileName     = '{0}_{1:dd.MM.yyyy_HH_mm}.rar' -f $TaskNumber, [DateTime]::Now
  $destArchiveFile = '{0}\{1}'                      -f $destPath, $arcFileName
  $tempArchiveFile = '{0}\{1}'                      -f $ENV:TEMP, $arcFileName

  [string[]] $mainfiles = ql MajorStudio.exe MajorStudioCore.bpl MajorStudioCx.bpl MajorStudioLib.bpl MfPackX318.bpl
  $files = [List[string]]::new(10)
  $files.AddRange($mainfiles)
  
  if($dlls) {
    switch ($dlls) {
      'farm' {$files.Add('mjs_farm.dll'); continue}
      'rst'  {$files.Add('mjs_rst.dll'); continue}
      'hr'   {$files.Add('mjs_hr.dll'); continue}
      'crm'  {$files.Add('mjs_crm.dll')}
    }
  } else {
    $files.Add('mjs_farm.dll')
  }

  $filesStr = [string] ($files.ToArray()).foreach({'"{0}\{1}"' -f $binPath, $_})
  cmd /c ('{0} a -ep "{1}" {2}' -f $rarPath, $tempArchiveFile, $filesStr)

  if ([File]::Exists($tempArchiveFile)) {
    New-Item -ItemType Directory -Force -Path $destPath | Out-Null
    Remove-Item -Path "$destPath\*.*"
    Write-Host $EL, 'Move file to', $destPath
    [void][File]::Move($tempArchiveFile, $destArchiveFile)
    Write-Host 'done'
  }  
}
