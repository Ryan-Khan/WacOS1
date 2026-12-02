# Enable or disable WacOS startup for the current user. No elevation needed.
param([switch]$Disable)
$ErrorActionPreference = 'Stop'
$startup = [Environment]::GetFolderPath('Startup')
$link = Join-Path $startup 'WacOS.lnk'
if ($Disable) {
    if (Test-Path $link) { Remove-Item -LiteralPath $link }
    Write-Host 'WacOS startup shortcut removed. Existing scheduled tasks are unchanged.'
    return
}
$roots = @('WacOS-Rust','WacOS')
$exe = $null
foreach ($root in $roots) {
    $candidate = Join-Path $env:LOCALAPPDATA "Programs\$root\bin\WacOSShell.exe"
    if (Test-Path -LiteralPath $candidate -PathType Leaf) { $exe = $candidate; break }
}
if (-not $exe) { throw 'WacOSShell.exe was not found in either installed edition.' }
$task = Get-ScheduledTask -TaskName 'WacOS' -ErrorAction SilentlyContinue
if ($task -and $task.State -ne 'Disabled') {
    Write-Host 'An enabled WacOS scheduled task already exists; no duplicate shortcut created. Check its action in Task Scheduler.'
    return
}
$ws = New-Object -ComObject WScript.Shell
$shortcut = $ws.CreateShortcut($link)
$shortcut.TargetPath = $exe
$shortcut.WorkingDirectory = Split-Path $exe
$shortcut.Description = 'WacOS desktop shell at Windows sign-in'
$shortcut.Save()
Write-Host "Startup enabled: $exe"
