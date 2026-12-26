# Puts the Tapeout widget in %LOCALAPPDATA%\TapeoutWidget, adds a Desktop shortcut and opens it. Run it again to update. Your streak is kept.
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:LOCALAPPDATA 'TapeoutWidget'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
foreach ($f in 'TapeoutWidget.ps1', 'tapeout.ico') { Copy-Item -LiteralPath (Join-Path $PSScriptRoot $f) -Destination $dir -Force; Unblock-File -LiteralPath (Join-Path $dir $f) }
$shell = New-Object -ComObject WScript.Shell
$own = Join-Path $dir 'Tapeout Widget.lnk'
$s = $shell.CreateShortcut($own)
$s.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$s.Arguments = '-NoProfile -STA -ExecutionPolicy RemoteSigned -WindowStyle Hidden -File "' + (Join-Path $dir 'TapeoutWidget.ps1') + '"'
$s.WorkingDirectory = $dir; $s.IconLocation = (Join-Path $dir 'tapeout.ico') + ',0'; $s.WindowStyle = 7; $s.Description = 'Tapeout: lesson streak'
$s.Save()
Copy-Item -LiteralPath $own -Destination ([Environment]::GetFolderPath('Desktop')) -Force
# Close a running widget of ours, so that the new version opens
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*-File*TapeoutWidget\TapeoutWidget.ps1*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
Start-Sleep -Milliseconds 500
Start-Process -FilePath $own
"Installed in $dir"
