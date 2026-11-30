#requires -Version 5.1
<#
.SYNOPSIS
Hash extracted Prefetch files and run PECmd without overwriting saved evidence.
.PARAMETER OutputRoot
Parent directory for a new, unique run directory (also used with custom paths).
Relative parameter paths are resolved against the caller's current directory.
#>
[CmdletBinding()]
param(
    [string]$PECmdPath,
    [string]$PfRoot,
    [string]$OutputRoot
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$labRoot = Split-Path -Parent $PSScriptRoot
if (-not $PECmdPath) { $PECmdPath = Join-Path $labRoot 'Tools\PECmd\PECmd.exe' }
if (-not $PfRoot) { $PfRoot = Join-Path $labRoot 'Extracted' }
if (-not $OutputRoot) { $OutputRoot = Join-Path $labRoot 'Results\Prefetch\runs' }

if (-not (Test-Path -LiteralPath $PECmdPath -PathType Leaf)) {
    throw "Missing PECmd executable: $PECmdPath . Download PECmd from https://ericzimmerman.github.io/ and extract it into Lab12/Tools/PECmd/, or pass -PECmdPath."
}
if (-not (Test-Path -LiteralPath $PfRoot -PathType Container)) {
    throw "Missing Prefetch input directory: $PfRoot . Export Windows/Prefetch from Autopsy, or pass -PfRoot."
}
$PECmdPath = (Resolve-Path -LiteralPath $PECmdPath).ProviderPath
$PfRoot = (Resolve-Path -LiteralPath $PfRoot).ProviderPath
$pfFiles = @(Get-ChildItem -LiteralPath $PfRoot -Filter '*.pf' -File -Recurse)
if ($pfFiles.Count -eq 0) {
    throw "No .pf files found in: $PfRoot . Export the files from vol3/Windows/Prefetch in Autopsy."
}
$nonEmpty = @($pfFiles | Where-Object Length -gt 0)
if ($nonEmpty.Count -eq 0) { throw "All .pf files in $PfRoot are empty; export usable Prefetch files first." }
if ($nonEmpty.Count -lt $pfFiles.Count) {
    Write-Warning "$($pfFiles.Count - $nonEmpty.Count) empty .pf file(s) found; preserved and included in the hash list. Review PECmd output for skipped files."
}

New-Item -ItemType Directory -Path $OutputRoot -Force | Out-Null
$OutputRoot = (Resolve-Path -LiteralPath $OutputRoot).ProviderPath
$runName = '{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss-fff'), ([guid]::NewGuid().ToString('N'))
$result = Join-Path $OutputRoot $runName
# No -Force: an existing run must never be reused.
New-Item -ItemType Directory -Path $result | Out-Null
$pfFiles | Get-FileHash -Algorithm SHA256 |
    Export-Csv -LiteralPath (Join-Path $result 'prefetch-sha256.csv') -NoTypeInformation -Encoding UTF8
Write-Host "Input: $PfRoot ($($pfFiles.Count) .pf files, $($nonEmpty.Count) non-empty)"
Write-Host "Output: $result"
try {
    & $PECmdPath -d $PfRoot --csv $result --csvf 'prefetch-summary.csv' |
        Tee-Object -FilePath (Join-Path $result 'pecmd-console.txt')
    $pecmdExitCode = $LASTEXITCODE
} catch {
    throw "Could not run PECmd. Check its .NET runtime and dependencies. Output directory: $result . $($_.Exception.Message)"
}
if ($pecmdExitCode -ne 0) {
    throw "PECmd failed with exit code $pecmdExitCode . Review $result and the console output; no successful analysis is claimed."
}
$summary = Join-Path $result 'prefetch-summary.csv'
if (-not (Test-Path -LiteralPath $summary -PathType Leaf)) {
    throw "PECmd exited with code 0 but did not create $summary . Review pecmd-console.txt for parsing errors."
}
if (@(Import-Csv -LiteralPath $summary).Count -eq 0) {
    throw "PECmd created an empty summary: $summary . Review pecmd-console.txt."
}
Write-Host "PECmd completed. Review $summary and pecmd-console.txt, including any per-file parsing errors."
