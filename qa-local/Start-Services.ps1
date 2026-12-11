param([switch]$Stop, [ValidateSet('all','fake','vite')] [string]$Only = 'all')
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
$runtime = Join-Path $PSScriptRoot 'runtime'
New-Item -ItemType Directory -Force $runtime | Out-Null
$services = @(
    @{ Name='fake'; Port=3100; Args='scripts/fake-pelli.mjs' }
    @{ Name='vite'; Port=1420; Args='node_modules/vite/bin/vite.js --config qa-local/vite.qa.ts --host 127.0.0.1 --strictPort' }
)
$services = $services | Where-Object { $Only -eq 'all' -or $_.Name -eq $Only }
if (!$Stop) {
    Get-Command node.exe | Out-Null
    foreach ($service in $services) {
        $entry = ($service.Args -split ' ')[0]
        if (!(Test-Path -LiteralPath $entry)) { throw "Missing entry point $entry" }
        $probe = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, $service.Port)
        try { $probe.Start() } finally { $probe.Stop() }
    }
}
foreach ($service in $services) {
    $record = Join-Path $runtime ($service.Name + '.process.json')
    if ($Stop) {
        if (!(Test-Path -LiteralPath $record)) { continue }
        $saved = Get-Content -Raw -LiteralPath $record | ConvertFrom-Json
        $process = Get-Process -Id $saved.Id -ErrorAction SilentlyContinue
        if ($process -and $process.StartTime.ToFileTimeUtc().ToString() -eq $saved.StartTime -and $process.Path -eq $saved.Path) {
            Stop-Process -Id $process.Id
        }
        continue
    }
    $env:FAKE_PELLI_DIR = Join-Path $runtime 'fake-state'
    $env:FAKE_PELLI_MODELS_DIR = Join-Path (Get-Location) 'models/maximum'
    $env:FAKE_PELLI_PAY_AFTER = '0'
    $env:FAKE_PELLI_AUTO_APPROVE = '0'
    $env:FAKE_PELLI_PORT = '3100'
    $node = (Get-Command node.exe).Source
    $name = $service.Name
    $process = Start-Process $node -ArgumentList $service.Args -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput (Join-Path $runtime "$name.out.log") `
        -RedirectStandardError (Join-Path $runtime "$name.err.log")
    @{ Id=$process.Id; Path=$node; StartTime=$process.StartTime.ToFileTimeUtc().ToString() } |
        ConvertTo-Json | Set-Content -LiteralPath $record
}
