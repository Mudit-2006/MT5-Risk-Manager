param(
    [Parameter(Mandatory)][string]$Editor,
    [string]$Source = 'RiskManager.mq5'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root '.build'
New-Item -ItemType Directory -Force -Path $build | Out-Null
$path = (Resolve-Path -LiteralPath (Join-Path $root $Source)).Path
$log = Join-Path $build (([IO.Path]::GetFileNameWithoutExtension($Source)) + '-' + [guid]::NewGuid().ToString('N') + '.log')
$process = Start-Process -FilePath $Editor -ArgumentList "/compile:`"$path`" /log:`"$log`"" -WindowStyle Hidden -PassThru
if (!$process.WaitForExit(60000)) { throw 'Compiler timed out' }
if (!(Test-Path -LiteralPath $log)) { throw 'Missing compiler log' }
$lines = Get-Content -LiteralPath $log -Encoding Unicode
$lines | Where-Object { $_ -match 'error|warning|Result:' }
if (!($lines -match 'Result: 0 errors, 0 warnings') -or !(Test-Path -LiteralPath ([IO.Path]::ChangeExtension($path, '.ex5')))) {
    throw "Check $log"
}
