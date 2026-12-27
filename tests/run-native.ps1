# Run the offline MQL script in a brand-new portable folder. Never copy
# configurations, account databases, trade history or an existing profile.
param(
    [Parameter(Mandatory)][string]$Editor,
    [Parameter(Mandatory)][string]$Terminal,
    [Parameter(Mandatory)][string]$Symbols
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if ((Split-Path -Leaf $Terminal) -ine 'terminal64.exe' -or
    (Split-Path -Leaf $Symbols) -ine 'symbols-0.dat') {
    throw 'Expected terminal64.exe and a cached symbols-0.dat containing EURUSD'
}
& (Join-Path $PSScriptRoot 'compile.ps1') -Editor $Editor
& (Join-Path $PSScriptRoot 'compile.ps1') -Editor $Editor -Source 'tests/NativeChecks.mq5'
$lab = Join-Path $root ('.build/native-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $lab | Out-Null
New-Item -ItemType Directory -Path "$lab\MQL5\Scripts","$lab\bases\Default\symbols" -Force | Out-Null
Copy-Item -LiteralPath $Terminal -Destination "$lab\terminal64.exe"
Copy-Item -LiteralPath $Symbols -Destination "$lab\bases\Default\symbols\symbols-0.dat"
Copy-Item -LiteralPath "$PSScriptRoot\NativeChecks.ex5" -Destination "$lab\MQL5\Scripts"
$settings = @(
    '[Common]', 'NewsEnable=0', '[Experts]', 'Enabled=1', 'AllowLiveTrading=0',
    'AllowDllImport=0', '[StartUp]', 'Script=NativeChecks', 'Symbol=EURUSD',
    'Period=H1', 'ShutdownTerminal=1'
)
$settings | Set-Content -LiteralPath "$lab\fixture.ini" -Encoding ascii
Write-Output "Isolated test folder $lab"
$arguments = '/portable /config:"' + $lab + '\fixture.ini"'
$process = Start-Process -FilePath "$lab\terminal64.exe" -ArgumentList $arguments -WindowStyle Hidden -WorkingDirectory $lab -PassThru
if (!$process.WaitForExit(60000)) {
    if ($process.Path -eq "$lab\terminal64.exe") { $process.Kill() }
    throw 'Test terminal timed out. Check cached EURUSD availability and the isolated logs.'
}
$log = Get-ChildItem "$lab\MQL5\Logs\*.log" | Select-Object -ExpandProperty FullName
$messages = Get-Content -LiteralPath $log -Encoding Unicode
$messages | Where-Object { $_ -match 'RM2 native checks|FAIL |Skipped\.' }
if (!($messages -match 'RM2 native checks [1-9][0-9]*, failures 0$')) {
    throw 'No successful native result in the new log'
}
$csv = @(Get-ChildItem "$lab\MQL5\Files\RiskReport_*.csv")
if ($csv.Count -ne 1) { throw 'Expected exactly one synthetic report' }
python "$PSScriptRoot\check_csv.py" $csv[0].FullName
if ($LASTEXITCODE -ne 0) { throw 'Native CSV verification failed' }
