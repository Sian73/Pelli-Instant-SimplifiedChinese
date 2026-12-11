$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
$fake = Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:3100/' -TimeoutSec 5
if ($fake.Content -notmatch '<title>Faux Pelli</title>') { throw 'Fake Pelli is not running on port 3100.' }
Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:1420/@vite/client' -TimeoutSec 5 | Out-Null
if (!(Get-Command cargo.exe -ErrorAction SilentlyContinue)) {
    $rustBin = Join-Path ([Environment]::GetFolderPath('UserProfile')) '.cargo/bin'
    if (Test-Path -LiteralPath (Join-Path $rustBin 'cargo.exe')) { $env:Path = "$rustBin;$env:Path" }
}
Get-Command cargo.exe,link.exe,node.exe | Out-Null
$env:PELLI_API_URL = 'http://127.0.0.1:3100'
$env:PELLI_LICENSE_PUBLIC_KEY = '6kpsY+KcUgq+9VB7Ey7F+ZVHdq6+vnuSQh7qaRRG0iw='
$env:PELLI_INSTANT_DISABLE_UPDATER = '1'
$env:WEBVIEW2_USER_DATA_FOLDER = Join-Path $PSScriptRoot 'runtime/webview'
node node_modules/@tauri-apps/cli/tauri.js dev --no-watch --config qa-local/tauri.qa.json
exit $LASTEXITCODE
