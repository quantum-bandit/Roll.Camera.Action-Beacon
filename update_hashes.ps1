# Recomputes SHA-256 hashes for every source listed in index.json and updates updatedAt.
$ErrorActionPreference = "Stop"
$indexPath = Join-Path $PSScriptRoot "index.json"
$index = Get-Content $indexPath -Raw | ConvertFrom-Json

foreach ($src in $index.sources) {
    $filePath = Join-Path $PSScriptRoot $src.file
    if (-not (Test-Path $filePath)) {
        throw "Missing source file: $filePath"
    }
    $ruleJson = Get-Content $filePath -Raw | ConvertFrom-Json
    $hash = (Get-FileHash $filePath -Algorithm SHA256).Hash.ToLower()
    $src.sha256 = $hash
    if ($ruleJson.version) { $src.version = [string]$ruleJson.version }
    if ($ruleJson.name) { $src.name = [string]$ruleJson.name }
    if ($null -ne $ruleJson.enabled) { $src.enabled = [bool]$ruleJson.enabled }
    if ($null -ne $ruleJson.priority) { $src.priority = [int]$ruleJson.priority }
    Write-Host "Updated $($src.id) v$($src.version) -> $hash"
}

$index.updatedAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
$json = $index | ConvertTo-Json -Depth 10
[System.IO.File]::WriteAllText($indexPath, $json + "`n", [System.Text.UTF8Encoding]::new($false))
Write-Host "Updated index.json at $($index.updatedAt)"
