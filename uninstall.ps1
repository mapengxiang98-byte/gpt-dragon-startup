param([switch]$Quiet)
$ErrorActionPreference = 'Stop'
$name = 'GPTDragonStartup'
$dest = $PSScriptRoot
$marker = Join-Path $dest '.gpt-dragon-startup.json'
if ((Split-Path $dest -Leaf) -ne $name -or -not (Test-Path $marker)) {
  throw 'Run uninstall.ps1 from the installed GPTDragonStartup directory.'
}
$identity = Get-Content -LiteralPath $marker -Raw | ConvertFrom-Json
if ($identity.application -ne $name) { throw 'Installation identity mismatch.' }
Get-Process $name -ErrorAction SilentlyContinue | Stop-Process
Get-Process $name -ErrorAction SilentlyContinue | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
Remove-ItemProperty -Path $run -Name $name -ErrorAction SilentlyContinue
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences' -Name (Join-Path $dest "$name.exe") -ErrorAction SilentlyContinue
$shortcut = Join-Path ([Environment]::GetFolderPath('Programs')) 'GPT Dragon Startup.lnk'
Remove-Item -LiteralPath $shortcut -Force -ErrorAction SilentlyContinue
foreach ($folder in @([Environment]::GetFolderPath('Programs'),[Environment]::GetFolderPath('DesktopDirectory'))) {
  Remove-Item -LiteralPath (Join-Path $folder 'ChatGPT (Dragon).lnk') -Force -ErrorAction SilentlyContinue
}
foreach ($p in @((Join-Path $env:APPDATA $name),(Join-Path $env:LOCALAPPDATA $name))) {
  if (Test-Path $p) { Remove-Item -LiteralPath $p -Recurse -Force }
}
for ($i=0; $i -lt 10; $i++) {
  try { Remove-Item -LiteralPath $dest -Recurse -Force; break }
  catch { if ($i -eq 9) { throw }; Start-Sleep -Milliseconds 500 }
}
if (-not $Quiet) { Write-Host 'GPT Dragon Startup removed. ChatGPT was not modified.' }
