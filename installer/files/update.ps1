#  GTAVI KhmerSub by MonyX (Fan-Made) - update checker. Started by "KhmerSub Update.bat" in the launcher's mods folder (Vodka Launcher, Vodka Continued, Larp More Better, Amer or Suspect).
#  It only talks to the mod's own GitHub page. When a newer version is there, it asks you first, downloads the
#  release ZIP, and runs that version's installer with the folders you used before. Your game folder is never changed.
param([switch]$CheckOnly, [switch]$TestDownload)   # -TestDownload: download + unzip the newest ZIP, install nothing
$ErrorActionPreference = "Stop"
$Repo     = "Sokmony123/GTA6-KhmerSub-Mod-by-MonyX"
$Page     = "https://github.com/$Repo/releases/latest"
$Telegram = "https://t.me/MonyXMod"
$Here     = $PSScriptRoot
$Mods     = Split-Path $Here -Parent
$Title    = "GTAVI KhmerSub by MonyX (Fan-Made) - Update"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
function OnTop {   # an invisible always-on-top owner, so popups never open hidden behind the console window
    $f = New-Object System.Windows.Forms.Form
    $f.TopMost = $true; $f.ShowInTaskbar = $false; $f.StartPosition = "CenterScreen"; $f.Opacity = 0; $f.Size = New-Object System.Drawing.Size(1, 1)
    $f.Show(); $f.Activate(); return $f
}
function Msg($m, $icon = "Information") { $o = OnTop; try { [void][System.Windows.Forms.MessageBox]::Show($o, $m, $Title, "OK", $icon) } finally { $o.Dispose() } }
function Ask($m) { $o = OnTop; try { return ([System.Windows.Forms.MessageBox]::Show($o, $m, $Title, "YesNo", "Question") -eq "Yes") } finally { $o.Dispose() } }
function Ver($s) { $s = ($s -replace '^[^\d]*', '') -replace '[^\d\.].*$', ''; if (($s -split '\.').Count -lt 2) { $s += ".0" }; try { return [version]$s } catch { return [version]"0.0" } }

Write-Host ""
Write-Host "  GTAVI KhmerSub by MonyX - checking for updates ..." -ForegroundColor Cyan
$mine = "0.0"; $vf = Join-Path $Here "version.txt"
if (Test-Path $vf) { $mine = (Get-Content $vf -TotalCount 1).Trim() }
Write-Host "  Installed version : V$mine"
try {
    $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers @{ "User-Agent" = "KhmerSub-Updater"; "Accept" = "application/vnd.github+json" } -TimeoutSec 30
} catch {
    Write-Host "  Could not reach GitHub: $($_.Exception.Message)" -ForegroundColor Red
    Msg "Could not reach GitHub to check for updates.`nCheck your internet connection and try again.`n`nYou can also look here yourself:`n$Page" "Warning"; exit 1
}
$latest = $rel.tag_name
Write-Host "  Newest on GitHub  : $latest  ($($rel.name))"
if (-not $TestDownload -and (Ver $latest) -le (Ver $mine)) {
    Write-Host "  You already have the newest version." -ForegroundColor Green
    if (-not $CheckOnly) { Msg "You already have the newest version (V$mine). Nothing to do.`n`nFound a wrong translation? Tell us on Telegram:`n$Telegram" }
    exit 0
}
if ($CheckOnly) { Write-Host "  A newer version is available: $latest" -ForegroundColor Yellow; exit 0 }
$zip = $rel.assets | Where-Object { $_.name -like "*.zip" } | Select-Object -First 1
$notes = [string]$rel.body; if ($notes.Length -gt 700) { $notes = $notes.Substring(0, 700) + " ..." }
if (-not $zip) {
    if (Ask "A newer version is out: $latest (you have V$mine).`n`nIt has no ZIP to download automatically yet. Open the download page?") { Start-Process $Page }
    exit 0
}
$mb = [math]::Round($zip.size / 1MB, 1)
if (-not $TestDownload -and -not (Ask "A newer version is out: $latest (you have V$mine).`n`n$notes`n`nDownload it ($mb MB) and install it now?`n`nClose the game and your launcher (Vodka Launcher / Vodka Continued / Larp More Better / Amer / Suspect) first. It takes about 5-8 minutes and needs about 25 GB free on the drive with your mods folder (for a short time).")) { exit 0 }
if (Get-Process | Where-Object { $_.ProcessName -match '^(game_scarlett_master|vodka|vodka-launcher|vodka-continued|vodka-continued-launcher|larp|larp-znver5|larp-launcher|larp-legacy|AmerLauncher|VIctory-Suspect-Launcher|suspect-classic|suspect-native)$' }) { Msg "Please close the game AND your launcher (Vodka Launcher / Vodka Continued / Larp More Better / Amer / Suspect) first, then run 'KhmerSub Update.bat' again." "Warning"; exit 1 }

# ---------- download with percent + time left ----------
$tmp = Join-Path $env:TEMP "GTA6_Khmer_update"
if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
New-Item -ItemType Directory $tmp | Out-Null
$file = Join-Path $tmp $zip.name
Write-Host "  Downloading $($zip.name) ($mb MB) ..." -ForegroundColor Cyan
Add-Type -AssemblyName System.Net.Http
$http = New-Object System.Net.Http.HttpClient; $http.DefaultRequestHeaders.Add("User-Agent", "KhmerSub-Updater")
$resp = $http.GetAsync($zip.browser_download_url, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead).Result
if (-not $resp.IsSuccessStatusCode) { Msg "Download failed ($([int]$resp.StatusCode)). Try again later, or download it yourself:`n$Page" "Error"; exit 1 }
$total = $resp.Content.Headers.ContentLength; if (-not $total) { $total = $zip.size }
$in = $resp.Content.ReadAsStreamAsync().Result; $out = [IO.File]::Create($file)
$buf = New-Object byte[] 262144; $got = 0; $t0 = Get-Date; $last = Get-Date "2000-01-01"
try {
    while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
        $out.Write($buf, 0, $n); $got += $n
        if (((Get-Date) - $last).TotalMilliseconds -ge 500) {
            $last = Get-Date; $el = ((Get-Date) - $t0).TotalSeconds; $pct = [math]::Floor(100 * $got / $total)
            $left = if ($got -gt 0 -and $el -gt 1) { [math]::Ceiling(($total - $got) / ($got / $el)) } else { 0 }
            Write-Progress -Activity "Downloading $latest" -Status ("{0}%  -  {1:N1} of {2:N1} MB  -  about {3} s left" -f $pct, ($got / 1MB), ($total / 1MB), $left) -PercentComplete $pct
            Write-Host ("`r  [{0,3}%]  {1:N1} of {2:N1} MB  |  about {3} s left   " -f $pct, ($got / 1MB), ($total / 1MB), $left) -NoNewline -ForegroundColor Cyan
        }
    }
} finally { $out.Close(); $in.Close(); $http.Dispose() }
Write-Progress -Activity "Downloading" -Completed; Write-Host ""
if ($got -ne $total -or ($zip.size -and $got -ne $zip.size)) { Msg "The download was not complete ($got of $($zip.size) bytes). Please try again." "Error"; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue; exit 1 }
# GitHub gives each release file a "digest" (sha256:...). If it is there, the ZIP must match it exactly.
$dg = [string]$zip.digest
if ($dg -match "^sha256:([0-9a-fA-F]{64})$") {
    $want = $Matches[1].ToUpper(); $have = (Get-FileHash $file -Algorithm SHA256).Hash.ToUpper()
    if ($have -ne $want) {
        Write-Host "  SHA-256 check FAILED: got $have, GitHub says $want" -ForegroundColor Red
        Msg "The downloaded ZIP is not the file on GitHub (SHA-256 check failed). Nothing was installed.`nPlease try again, or download it yourself:`n$Page" "Error"
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue; exit 1
    }
    Write-Host "  SHA-256 check OK ($($have.Substring(0, 16))...)" -ForegroundColor Green
} else { Write-Host "  (GitHub gave no SHA-256 for this file: the size check passed, going on)" -ForegroundColor DarkGray }

# ---------- unzip and run the new installer with the same folders ----------
Write-Host "  Unzipping ..." -ForegroundColor Cyan
Expand-Archive $file (Join-Path $tmp "x") -Force
$inst = Get-ChildItem (Join-Path $tmp "x") -Recurse -Filter "installer.ps1" | Where-Object { $_.Directory.Name -eq "files" } | Select-Object -First 1
if (-not $inst) { Msg "The downloaded ZIP has no installer inside. Please download it yourself:`n$Page" "Error"; exit 1 }
if ($TestDownload) { Write-Host "  TEST: downloaded + unzipped OK, installer found: $($inst.FullName)" -ForegroundColor Green; exit 0 }
$game = ""; $gf = Join-Path $Here "game_path.txt"
if (Test-Path $gf) { $game = (Get-Content $gf -TotalCount 1 -Encoding utf8).Trim() }
Write-Host "  Starting the $latest installer ..." -ForegroundColor Cyan
$a = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$($inst.FullName)`"", "-Mode", "install", "-ModsPath", "`"$Mods`"")
if ($game -and (Test-Path $game)) { $a += @("-GamePath", "`"$game`"") }
$p = Start-Process powershell -ArgumentList $a -NoNewWindow -Wait -PassThru
if ($p.ExitCode -eq 0) { Write-Host "  Updated to $latest." -ForegroundColor Green; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }
else {
    $bat = Get-ChildItem (Join-Path $tmp "x") -Recurse -Filter "Install Khmer.bat" | Select-Object -First 1
    $where = if ($bat) { $bat.DirectoryName } else { $tmp }
    Write-Host "  The update did not finish. Run Install Khmer.bat again from the new ZIP:" -ForegroundColor Red
    Write-Host "  $where" -ForegroundColor Red
    Msg "The update did not finish. Run Install Khmer.bat again from the new ZIP.`n`nThe new version is unzipped here:`n$where`n`n(Details: install_log.txt in that folder.)" "Error"
}
exit $p.ExitCode
