param([switch]$NoAutoStart, [string]$GPTPath)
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
$target = $null
if ($GPTPath) {
  $resolved = (Resolve-Path -LiteralPath $GPTPath).Path
  if ([IO.Path]::GetExtension($resolved) -ne '.exe') { throw '-GPTPath must point to an executable.' }
  $target = $resolved
} else {
  $apps = @(Get-StartApps | Where-Object { $_.Name -eq 'ChatGPT' -or $_.Name -eq 'Codex' })
  $preferred = @($apps | Where-Object { $_.AppID -like 'OpenAI.Codex*' })
  if ($preferred.Count -eq 1) { $apps = $preferred }
  if ($apps.Count -eq 1 -and $apps[0].AppID -match '^[^!]+![^!]+$') { $target = 'shell:AppsFolder\' + $apps[0].AppID }
  if (-not $target) { throw 'Cannot uniquely locate ChatGPT. Run install.ps1 -GPTPath "C:\path\ChatGPT.exe".' }
}
try {
  & "$PSScriptRoot\build.ps1" -Out $stage
  foreach ($f in @('GPTDragonStartup.exe','ChatGPTDragonLauncher.exe','assets\intro.mp4','assets\loop.mp4','assets\intro-last.png')) {
    if (-not (Test-Path (Join-Path $stage $f))) { throw "Build output missing: $f" }
  }
  Copy-Item "$PSScriptRoot\third-party" $stage -Recurse
  Copy-Item "$PSScriptRoot\NOTICE.md" $stage
  @{ target = $target } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $stage 'target.json') -Encoding UTF8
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
    Set-ItemProperty -Path $run -Name $name -Value ('"' + $dest + '\ChatGPTDragonLauncher.exe"')
  }
  $shortcutPath = Join-Path ([Environment]::GetFolderPath('Programs')) 'GPT Dragon Startup.lnk'
  $shell = New-Object -ComObject WScript.Shell
  $shortcut = $shell.CreateShortcut($shortcutPath)
  $shortcut.TargetPath = Join-Path $dest "ChatGPTDragonLauncher.exe"
  $shortcut.Arguments = '--settings'
  $shortcut.WorkingDirectory = $dest
  $shortcut.Save()
  foreach ($folder in @([Environment]::GetFolderPath('Programs'),[Environment]::GetFolderPath('DesktopDirectory'))) {
    $entry = $shell.CreateShortcut((Join-Path $folder 'ChatGPT (Dragon).lnk'))
    $entry.TargetPath = Join-Path $dest 'ChatGPTDragonLauncher.exe'
    $entry.WorkingDirectory = $dest
    $entry.Save()
  }
  Start-Process (Join-Path $dest 'ChatGPTDragonLauncher.exe')
  Write-Host "Installed: $dest"
  Write-Host 'Use ChatGPT (Dragon) to open ChatGPT and the animation together.'
  if ($backup) { Write-Host "Previous install preserved: $backup" }
} catch {
  if ($backup -and (Test-Path $backup) -and -not (Test-Path $dest)) {
    Move-Item -LiteralPath $backup -Destination $dest
  }
  throw
} finally {
  if (Test-Path $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
}
