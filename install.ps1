param([switch]$NoAutoStart)
$ErrorActionPreference = 'Stop'
$name = 'GPTDragonStartup'
$dest = Join-Path $env:LOCALAPPDATA "Programs\$name"
$marker = '.gpt-dragon-startup.json'
$stage = Join-Path ([IO.Path]::GetTempPath()) ('gpt-dragon-' + [guid]::NewGuid().ToString('N'))
$backup = $null
if (Get-Process GPTBootAnimation,AIBootAnimations -ErrorAction SilentlyContinue) {
  throw 'Please exit the existing GPT/AI boot-animation helper from its tray menu, then run this installer again.'
}
if ((Test-Path $dest) -and -not (Test-Path (Join-Path $dest $marker))) {
  throw "The destination already exists and is not managed by this installer: $dest"
}
try {
  & "$PSScriptRoot\build.ps1" -Out $stage
  foreach ($f in @('GPTDragonStartup.exe','assets\intro.mp4','assets\loop.mp4','assets\intro-last.png')) {
    if (-not (Test-Path (Join-Path $stage $f))) { throw "Build output missing: $f" }
  }
  Copy-Item "$PSScriptRoot\third-party" $stage -Recurse
  Copy-Item "$PSScriptRoot\NOTICE.md" $stage
  [IO.File]::WriteAllText((Join-Path $stage $marker), '{"application":"GPTDragonStartup","version":"1.0.0"}')
  Get-Process $name -ErrorAction SilentlyContinue | Stop-Process
  Get-Process $name -ErrorAction SilentlyContinue | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Force -Path (Split-Path $dest -Parent) | Out-Null
  if (Test-Path $dest) {
    $backup = $dest + '.backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss')
    Move-Item -LiteralPath $dest -Destination $backup
  }
  Move-Item -LiteralPath $stage -Destination $dest
  $run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
  if (-not $NoAutoStart) {
    New-Item -Path $run -Force | Out-Null
    Set-ItemProperty -Path $run -Name $name -Value ('"' + $dest + '\' + $name + '.exe"')
  }
  $shortcutPath = Join-Path ([Environment]::GetFolderPath('Programs')) 'GPT Dragon Startup.lnk'
  $shell = New-Object -ComObject WScript.Shell
  $shortcut = $shell.CreateShortcut($shortcutPath)
  $shortcut.TargetPath = Join-Path $dest "$name.exe"
  $shortcut.Arguments = '--settings'
  $shortcut.WorkingDirectory = $dest
  $shortcut.Save()
  Start-Process (Join-Path $dest "$name.exe") -ArgumentList '--settings'
  Write-Host "Installed: $dest"
  Write-Host 'Open ChatGPT, then use the moon tray icon to play the intro once.'
  if ($backup) { Write-Host "Previous install preserved: $backup" }
} catch {
  if ($backup -and (Test-Path $backup) -and -not (Test-Path $dest)) {
    Move-Item -LiteralPath $backup -Destination $dest
  }
  throw
} finally {
  if (Test-Path $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
}
