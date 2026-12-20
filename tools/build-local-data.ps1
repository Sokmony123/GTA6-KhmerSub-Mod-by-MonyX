param(
    [Parameter(Mandatory = $true)]
    [string]$Memory,

    [string]$OutputDir = (Join-Path (Split-Path $PSScriptRoot -Parent) 'local-build'),
    [int]$MaxMegabytes = 3
)

$ErrorActionPreference = 'Stop'
if ($MaxMegabytes -lt 1 -or $MaxMegabytes -gt 3) {
    throw 'MaxMegabytes must be between 1 and 3. ViceHook file reads are limited to 4 MB.'
}
$Memory = (Resolve-Path -LiteralPath $Memory).Path
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$OutputDir = (Resolve-Path -LiteralPath $OutputDir).Path
$utf8 = New-Object System.Text.UTF8Encoding($false)
$limit = $MaxMegabytes * 1MB
$parts = New-Object 'System.Collections.Generic.List[string]'
$sb = New-Object System.Text.StringBuilder
$bytes = 0
$translated = 0

foreach ($row in (Import-Csv -LiteralPath $Memory -Encoding UTF8)) {
    if ($row.status -ne 'done') { continue }
    $english = ([string]$row.english_text -replace '[\t\r\n]+', ' ').Trim()
    $khmer = ([string]$row.khmer_translation -replace '[\t\r\n]+', ' ').Trim()
    if (-not $english -or -not $khmer) { continue }

    $line = "$english`t$khmer`n"
    $lineBytes = $utf8.GetByteCount($line)
    if ($bytes + $lineBytes -gt $limit -and $sb.Length -gt 0) {
        $parts.Add($sb.ToString())
        [void]$sb.Clear()
        $bytes = 0
    }
    [void]$sb.Append($line)
    $bytes += $lineBytes
    $translated++
}
if ($sb.Length -gt 0) { $parts.Add($sb.ToString()) }

Get-ChildItem -LiteralPath $OutputDir -Filter 'khmer_*.tsv' -File -ErrorAction SilentlyContinue |
    Remove-Item -Force
for ($i = 0; $i -lt $parts.Count; $i++) {
    $path = Join-Path $OutputDir ("khmer_{0}.tsv" -f ($i + 1))
    [IO.File]::WriteAllText($path, $parts[$i], $utf8)
}

Write-Host ("Built {0} translated lines in {1} TSV file(s) under {2}" -f $translated, $parts.Count, $OutputDir)
Write-Host 'The generated data was not copied to any game or launcher folder.'
