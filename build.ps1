# Build TTBuddyAI: syntax check -> compile exe -> installer.
# Usage:  powershell -ExecutionPolicy Bypass -File .\build.ps1 [-ExeOnly]
param([switch]$ExeOnly)
$ErrorActionPreference = 'Stop'

$root   = $PSScriptRoot
$script = Join-Path $root 'TTBuddyAI_v2.ahk'
$dist   = Join-Path $root 'dist'
$exe    = Join-Path $dist 'TTBuddyAI.exe'
$iss    = Join-Path $root 'installer\TTBuddyAI.iss'

# Interpreter that goes into the exe: the project copy in tools\ if present, else the installed one.
$ahk     = Join-Path $root 'tools\AutoHotkey-2.0.33\AutoHotkey64.exe'
if (-not (Test-Path $ahk)) { $ahk = "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe" }
$ahk2exe = "$env:ProgramFiles\AutoHotkey\Compiler\Ahk2Exe.exe"
$iscc    = "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"

function Invoke-Tool($file, $argline, $seconds) {
    $o = [IO.Path]::GetTempFileName(); $e = [IO.Path]::GetTempFileName()
    $p = Start-Process -FilePath $file -ArgumentList $argline -PassThru -NoNewWindow `
         -RedirectStandardOutput $o -RedirectStandardError $e
    $null = $p.Handle   # keeps ExitCode readable after exit
    if (-not $p.WaitForExit($seconds * 1000)) { $p.Kill(); throw "Timeout: $file" }
    $p.WaitForExit()
    $text = @(Get-Content $o) + @(Get-Content $e)
    $text | Write-Host
    return $p.ExitCode
}

Write-Host "AutoHotkey $((Get-Item $ahk).VersionInfo.FileVersion): $ahk"

# 1. Load-only syntax check (installs no hotkeys).
$code = Invoke-Tool $ahk "/ErrorStdOut /validate `"$script`"" 10
if ($code -ne 0) { throw "Syntax check failed (exit $code)" }
Write-Host 'Syntax OK'

# 2. Compile. In AutoHotkey v2 the base file is the interpreter itself.
New-Item -ItemType Directory -Force $dist | Out-Null
$code = Invoke-Tool $ahk2exe "/in `"$script`" /out `"$exe`" /base `"$ahk`" /silent verbose" 60
if ($code -ne 0 -or -not (Test-Path $exe)) { throw "Ahk2Exe failed (exit $code)" }
Write-Host "Compiled: $exe"
if ($ExeOnly) { return }

# 3. Installer.
$code = Invoke-Tool $iscc "/Qp `"$iss`"" 120
if ($code -ne 0) { throw "Inno Setup failed (exit $code)" }
Get-ChildItem $dist | ForEach-Object {
    '{0}  {1:N0} bytes  SHA256 {2}' -f $_.Name, $_.Length, (Get-FileHash $_.FullName).Hash
}
