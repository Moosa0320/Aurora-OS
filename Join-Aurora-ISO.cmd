@echo off
setlocal
cd /d "%~dp0" || exit /b 1
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $iso='Aurora-Polaris-1.0-amd64.iso'; $parts=1..17 | ForEach-Object { $p=Get-Item -LiteralPath ('{0}.{1:000}' -f $iso,$_); if($p.Length -ne [Math]::Min(268435456L,4382785536L-($_-1)*268435456L)){throw ('Incomplete part '+$p.Name)}; $p }; $tmp=$iso+'.partial'; $out=[IO.File]::Open($tmp,'CreateNew','Write'); try {foreach($p in $parts){Write-Host $p.Name; $infile=$p.OpenRead(); try {$infile.CopyTo($out)} finally {$infile.Dispose()}}} finally {$out.Dispose()}; $sha=[Security.Cryptography.SHA256]::Create(); $stream=[IO.File]::OpenRead($tmp); try {$hash=[BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','')} finally {$stream.Dispose(); $sha.Dispose()}; if($hash -ne 'b475c1a7c54a66bd363985f120c3dfe7bc5603a626f3d94a833463e1182ec8bb'){throw 'ISO checksum mismatch'}; [IO.File]::Move($tmp,$iso); Write-Host 'Verified ISO ready.'"
if errorlevel 1 (
 echo Assembly failed. Check available space, existing files and download sizes.
 pause
 exit /b 1
)
pause
