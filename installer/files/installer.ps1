#  GTAVI KhmerSub by MonyX (Fan-Made) V5.0.1 - installer / uninstaller (started by "Install Khmer.bat" / "Uninstall Khmer.bat")
#  Uses only Windows PowerShell + the bundled vicerpf. Never changes the game folder; writes only into the
#  Vodka Launcher "mods" folder (the same way any vicerpf mod is installed).
param([ValidateSet("install", "uninstall", "buildonly")][string]$Mode = "install", [string]$OutDir = "", [switch]$NoPopup, [string]$GamePath = "", [string]$ModsPath = "")
$ErrorActionPreference = "Stop"
$Version  = "5.0.1"
$Telegram = "https://t.me/MonyXMod"
$Title    = "GTAVI KhmerSub by MonyX (Fan-Made) V$Version"
$Files = $PSScriptRoot
$Root  = Split-Path $Files -Parent
$V     = Join-Path $Files "vicerpf\vicerpf.exe"
$Log   = Join-Path $Root "install_log.txt"
$Work  = Join-Path $env:TEMP "GTA6_Khmer_work"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

function Say($m, $color = "Gray") { Write-Host $m -ForegroundColor $color; Add-Content $Log ("{0}  {1}" -f (Get-Date -Format "HH:mm:ss"), $m) -Encoding utf8 }
function OnTop {   # an invisible always-on-top owner, so popups never open hidden behind the console window
    $f = New-Object System.Windows.Forms.Form
    $f.TopMost = $true; $f.ShowInTaskbar = $false; $f.StartPosition = "CenterScreen"; $f.Opacity = 0; $f.Size = New-Object System.Drawing.Size(1, 1)
    $f.Show(); $f.Activate(); return $f
}
function Popup($msg, $icon = "Information") {
    if ($NoPopup) { return }
    $o = OnTop; try { [void][System.Windows.Forms.MessageBox]::Show($o, $msg, $Title, "OK", $icon) } finally { $o.Dispose() }
}
function Ask($msg) {   # Yes / No question; with -NoPopup the answer is always Yes
    if ($NoPopup) { return $true }
    $o = OnTop; try { return ([System.Windows.Forms.MessageBox]::Show($o, $msg, $Title, "YesNo", "Question") -eq "Yes") } finally { $o.Dispose() }
}
function Fail($msg) { Write-Host ""; Say "ERROR: $msg" Red; Popup $msg "Error"; exit 1 }
function Pick($desc) {
    $d = New-Object System.Windows.Forms.FolderBrowserDialog; $d.Description = $desc
    $o = OnTop; try { if ($d.ShowDialog($o) -eq "OK") { return $d.SelectedPath } else { return $null } } finally { $o.Dispose() }
}

# ---------- progress: percent + time left (each step has a weight = its usual seconds) ----------
$Steps = [ordered]@{ read = 12; fonts = 5; build = 5; check = 10; install = 200 }   # measured on the owner's PC (V4.2.1 real installs, 2026-12-22); other PCs scale by the real speed
if ($Mode -eq "buildonly") { $Steps.Remove("check"); $Steps.Remove("install") }
$script:T0 = Get-Date; $script:DoneW = 0; $script:StepName = ""; $script:StepW = 0; $script:StepT = Get-Date
$TotalW = ($Steps.Values | Measure-Object -Sum).Sum
function Fmt($sec) { if ($sec -lt 60) { return "less than 1 min" }; $m = [math]::Ceiling($sec / 60); return "about $m min" }
function Show-Progress([double]$inStep, [string]$what) {
    # $inStep = 0..1 inside the current step. Time left = remaining weight x (real speed so far).
    $w = $script:DoneW + $script:StepW * [math]::Min(0.99, $inStep)
    $pct = [math]::Min(99, [math]::Floor(100 * $w / $TotalW))
    $el = ((Get-Date) - $script:T0).TotalSeconds
    $speed = if ($w -gt 5 -and $el -gt 10) { $el / $w } else { 1.0 }
    $left = Fmt (($TotalW - $w) * $speed)
    $line = "  [{0,3}%]  {1}  |  {2} left  |  {3:mm\:ss} so far" -f $pct, $what, $left, ((Get-Date) - $script:T0)
    Write-Progress -Activity "$Title - $Mode" -Status ("{0}%  -  {1}  -  {2} left" -f $pct, $what, $left) -PercentComplete $pct
    Write-Host ("`r" + $line.PadRight(110).Substring(0, 110)) -NoNewline -ForegroundColor Cyan
}
function Start-Step($name, $what) {
    if ($script:StepName) { $script:DoneW += $script:StepW }
    $script:StepName = $name; $script:StepW = $Steps[$name]; $script:StepT = Get-Date
    Write-Host ""; Add-Content $Log ("{0}  {1}" -f (Get-Date -Format "HH:mm:ss"), $what) -Encoding utf8
    Show-Progress 0 $what
}
function Wait-Tick([scriptblock]$isDone, $what, $expected) {
    # while a long job runs: move the bar smoothly (never past 99% of the step), once per second
    while (-not (& $isDone)) {
        $f = ((Get-Date) - $script:StepT).TotalSeconds / $expected
        Show-Progress (1 - [math]::Exp(-1.2 * $f)) $what   # fast at first, slows near the end, never "done" early
        Start-Sleep -Milliseconds 1000
    }
}
function Vice([string[]]$a, $what = "", $expected = 0) {
    # vicerpf prints progress "note:" lines on stderr: that's not an error, only its exit code counts
    $o = "$Work.out.txt"; $e = "$Work.err.txt"
    $q = ($a | ForEach-Object { if ($_ -match '[\s"]') { '"' + ($_ -replace '"', '\"') + '"' } else { $_ } }) -join " "
    $p = Start-Process -FilePath $V -ArgumentList $q -NoNewWindow -PassThru -RedirectStandardOutput $o -RedirectStandardError $e
    $null = $p.Handle   # keeps the exit code readable
    if ($what) { Wait-Tick { $p.HasExited } $what $expected } else { $p.WaitForExit() }
    $p.WaitForExit()
    $out = ((Get-Content $o -Raw -ErrorAction SilentlyContinue) + (Get-Content $e -Raw -ErrorAction SilentlyContinue))
    Remove-Item $o, $e -ErrorAction SilentlyContinue
    Add-Content $Log $out -Encoding utf8
    if ($p.ExitCode -ne 0) { throw "vicerpf failed ($($p.ExitCode)): $($a[0..3] -join ' ')" }
    return $out
}
trap {
    Write-Host ""; Say "ERROR: $_" Red
    Popup "Something went wrong. See install_log.txt (your game folder was not changed)." "Error"
    exit 1
}

# ---------- finding the folders: the player picks the MAIN folder, we look only inside it (nothing else on the PC) ----------
function Find-Game($p) {
    if (-not $p -or -not (Test-Path $p)) { return $null }
    if (Test-Path (Join-Path $p "game_scarlett_master.exe")) { return (Resolve-Path $p).Path }
    $hit = Get-ChildItem $p -Recurse -Depth 3 -Filter "game_scarlett_master.exe" -File -ErrorAction SilentlyContinue |
        Where-Object { Test-Path (Join-Path $_.DirectoryName "data.rpf") } | Select-Object -First 1
    if ($hit) { return $hit.DirectoryName }; return $null
}
function Find-Mods($p) {
    if (-not $p -or -not (Test-Path $p)) { return $null }
    if ((Split-Path $p -Leaf) -ieq "mods") { return (Resolve-Path $p).Path }
    if (Test-Path (Join-Path $p "mods") -PathType Container) { return (Join-Path (Resolve-Path $p).Path "mods") }
    $exe = Get-ChildItem $p -Recurse -Depth 2 -Filter "vodka*.exe" -File -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($exe) {
        $m = Join-Path $exe.DirectoryName "mods"
        if (-not (Test-Path $m)) { New-Item -ItemType Directory $m | Out-Null; Say "Made the 'mods' folder next to $($exe.Name)." }
        return $m
    }
    $hit = Get-ChildItem $p -Recurse -Depth 2 -Directory -Filter "mods" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($hit) { return $hit.FullName }; return $null
}
Set-Content $Log "" -Encoding utf8
Write-Host ""
Write-Host "  ==========================================================" -ForegroundColor Cyan
Write-Host "    $Title  ($Mode)" -ForegroundColor Cyan
Write-Host "    Join us on Telegram: $Telegram" -ForegroundColor Cyan
Write-Host "  ==========================================================" -ForegroundColor Cyan
Write-Host ""

# ---------- 1. the two folders ----------
$game = $null; $mods = $null
if ($GamePath) { $game = Find-Game $GamePath; if (-not $game) { Fail "No GTA VI game found in $GamePath. Nothing was changed." } }
if ($ModsPath) { $mods = Find-Mods $ModsPath; if (-not $mods) { Fail "No Vodka Launcher 'mods' folder found in $ModsPath. Nothing was changed." } }
if (-not $game) {
    Popup "Step 1 of 2: choose the folder where GTA VI is installed.`n`nAny folder that contains the game is fine, for example:`nC:\Games\Grand Theft Auto VI`n`nThe installer finds the game inside it by itself."
    for ($try = 1; $try -le 3 -and -not $game; $try++) {
        $p = Pick "Step 1 of 2: choose your GTA VI folder (for example C:\Games\Grand Theft Auto VI)"
        if (-not $p) { Fail "Cancelled. Nothing was changed." }
        Write-Host "  Looking for GTA VI in $p ..." -ForegroundColor DarkGray
        $game = Find-Game $p
        if (-not $game) { Popup "GTA VI was not found in:`n$p`n`n(Looking for game_scarlett_master.exe.) Please choose the folder where GTA VI is installed." "Warning" }
    }
    if (-not $game) { Fail "No GTA VI game folder found. Nothing was changed." }
}
if (-not $mods) {
    Popup "Step 2 of 2: choose your Vodka Launcher folder.`n`nFor example: C:\Games\Vodka Launcher`n`nThe installer finds its 'mods' folder by itself."
    for ($try = 1; $try -le 3 -and -not $mods; $try++) {
        $p = Pick "Step 2 of 2: choose your Vodka Launcher folder (for example C:\Games\Vodka Launcher)"
        if (-not $p) { Fail "Cancelled. Nothing was changed." }
        $mods = Find-Mods $p
        if (-not $mods) { Popup "No Vodka Launcher was found in:`n$p`n`nPlease choose the Vodka Launcher folder (the one with the launcher .exe or a 'mods' folder)." "Warning" }
    }
    if (-not $mods) { Fail "No Vodka Launcher 'mods' folder found. Nothing was changed." }
}
Say "Game folder : $game"
Say "Mods folder : $mods"

# ---------- 2. the game must be closed ----------
if ($Mode -ne "buildonly" -and (Get-Process | Where-Object { $_.ProcessName -match '^(vodka|game_scarlett_master)$' })) {
    Fail "Please close the game AND Vodka Launcher first, then run this again."
}
$Upd = Join-Path $mods "KhmerSub-by-MonyX"; $UpdBat = Join-Path $mods "KhmerSub Update.bat"

# ---------- uninstall ----------
if ($Mode -eq "uninstall") {
    Say "Removing the Khmer translation (about 1-2 minutes) ..." Cyan
    $list = Vice @("--layer", "vodka", "mod", "list", "--mods", $mods)
    if ($list -notmatch "KhmerNative") { Popup "The Khmer translation is not installed."; exit 0 }
    $Steps = [ordered]@{ install = 120 }; $TotalW = 120
    Start-Step "install" "Removing the Khmer and rebuilding the game archives"
    Vice @("--layer", "vodka", "mod", "uninstall", $game, "KhmerNative", "--mods", $mods) "Removing the Khmer and rebuilding the game archives" 120 | Out-Null
    Remove-Item $Upd -Recurse -Force -ErrorAction SilentlyContinue; Remove-Item $UpdBat -Force -ErrorAction SilentlyContinue
    Write-Progress -Activity $Title -Completed; Write-Host ""
    Say "Removed. The game is back to normal." Green
    Popup "Removed. The game is back to normal (Italian included)."
    exit 0
}

# ---------- 3. space ----------
$free = [math]::Round((Get-PSDrive ($mods.Substring(0, 1))).Free / 1GB, 1)
$have = 0; $r = Join-Path $mods "rpf"
if (Test-Path $r) { $have = [math]::Round(((Get-ChildItem $r -Recurse -File | Measure-Object Length -Sum).Sum) / 1GB, 1) }
$need = [math]::Max(5, 25 - $have)
$why = if ($have -ge 1) { " - the $have GB of game archives already in the mods folder get reused" } else { " - about 20 GB of it is the rebuilt game archives, uninstall gives it back" }
Say "Free space on drive $($mods.Substring(0,1)): $free GB (needs about $need GB$why)"
if ($Mode -ne "buildonly" -and $free -lt $need) {
    Fail "Not enough disk space: about $need GB free is needed on drive $($mods.Substring(0,1)): (you have $free GB)."
}
Say "This usually takes 4-7 minutes. The bar below shows how far it is and the time left." Yellow

# ---------- 4. read the player's own game text ----------
$t0 = Get-Date
if (Test-Path $Work) { Remove-Item $Work -Recurse -Force }
New-Item -ItemType Directory -Force (Join-Path $Work "bases") | Out-Null
Add-Type -Path (Join-Path $Files "KhmerBuilder.cs")
$parts = @(
    @("lang_en",  "data.rpf/8410e9bb60b98d7e.rpf"), @("lang_it",  "data.rpf/171e842fc8904b0a.rpf"), @("lang_pl", "data.rpf/7d7a577c510459de.rpf"),
    @("story_en", "pack/story000/story000.rpf/4c1f373f979f756c.rpf"), @("story_it", "pack/story000/story000.rpf/8fefaa5512dd40a1.rpf"),
    @("mg_en",    "pack/shared_minigame000/shared_minigame000.rpf/01ef8ac24f7008a2.rpf"), @("mg_it", "pack/shared_minigame000/shared_minigame000.rpf/ba05beec8fb102d7.rpf"))
Start-Step "read" "Reading your game's text"
$i = 0
foreach ($p in $parts) {
    $i++; $what = "Reading your game's text ($i of $($parts.Count))"
    Show-Progress (($i - 1) / $parts.Count) $what
    try { Vice @("convert", "$game\$($p[1])", "-o", (Join-Path $Work $p[0])) | Out-Null }
    catch { Fail "Could not read the game text. This translation is only for game build 1.0.2.1 (see install_log.txt)." }
}
Start-Step "fonts" "Reading the fonts and start-up tables"
$plan = @(Get-Content (Join-Path $Files "mod_plan.txt") -Encoding utf8 | Where-Object { $_ -like "patch`t*" }); $j = 0
foreach ($line in $plan) {
    $j++; Show-Progress (($j - 1) / [math]::Max(1, $plan.Count)) "Reading the fonts and start-up tables ($j of $($plan.Count))"
    $f = $line -split "`t"   # base = the player's own original(s), joined in order (Italian, then English)
    $dst = Join-Path $Work ("bases\" + ($f[2] -split "/")[-1])
    $out = [IO.File]::Create($dst)
    try {
        foreach ($src in ($f[1] -split "\|")) {
            $tmp = "$dst.part"
            cmd /c "`"$V`" cat `"$game\$src`" > `"$tmp`"" | Out-Null
            if ($LASTEXITCODE -ne 0) { throw "Could not read a game file: $src" }
            $b = [IO.File]::ReadAllBytes($tmp); $out.Write($b, 0, $b.Length); Remove-Item $tmp
        }
    } finally { $out.Close() }
}

# ---------- 5. build the mod (in the background, so the bar keeps moving) ----------
$mod = if ($OutDir) { $OutDir } else { Join-Path $Work "KhmerNative" }
if (Test-Path $mod) { Remove-Item $mod -Recurse -Force }
Start-Step "build" "Putting the Khmer into the game text"
$ps = [powershell]::Create()
[void]$ps.AddScript({ param($a, $b, $c) [KhmerBuilder]::Build($a, $b, $c) }).AddArgument($Files).AddArgument($Work).AddArgument($mod)
$h = $ps.BeginInvoke()
Wait-Tick { $h.IsCompleted } "Putting the Khmer into the game text" $Steps["build"]
try { $rep = $ps.EndInvoke($h); if ($ps.Streams.Error.Count) { throw $ps.Streams.Error[0].Exception }; Write-Host ""; Say ([string]$rep) }
catch {
    $ex = $_.Exception; while ($ex.InnerException) { $ex = $ex.InnerException }; $msg = $ex.Message
    Add-Content $Log $msg -Encoding utf8
    if ($msg -match "GAME_VERSION") { Fail "Your game is not build 1.0.2.1, which this translation was made for. Nothing was changed." }
    Fail "Building the mod failed. See install_log.txt"
} finally { $ps.Dispose() }
if ($Mode -eq "buildonly") { Write-Progress -Activity $Title -Completed; Say "Build only: mod written to $mod" Green; exit 0 }
Start-Step "check" "Checking the mod against your game"
Vice @("mod", "check", $game, $mod) "Checking the mod against your game" $Steps["check"] | Out-Null

# ---------- 6. install ----------
$loader = Join-Path $mods "vicerpf_mods.dll"
if (-not (Test-Path $loader)) { Copy-Item (Join-Path $Files "vicerpf\vicerpf_mods.dll") $loader; Write-Host ""; Say "Added the mod loader (vicerpf_mods.dll) to the mods folder." }
Start-Step "install" "Installing into the game (the big story archive takes the longest)"
Vice @("--layer", "vodka", "mod", "install", $game, $mod, "--mods", $mods) "Installing into the game (the big story archive takes the longest)" $Steps["install"] | Out-Null
Remove-Item $Work -Recurse -Force -ErrorAction SilentlyContinue

# ---------- 7. the update button: "KhmerSub Update.bat" in the mods folder ----------
try {
    New-Item -ItemType Directory -Force $Upd | Out-Null
    Copy-Item (Join-Path $Files "update.ps1") (Join-Path $Upd "update.ps1") -Force
    Set-Content (Join-Path $Upd "version.txt") $Version -Encoding ascii
    Set-Content (Join-Path $Upd "game_path.txt") $game -Encoding utf8
    # The update runs FROM this .bat, so it is only rewritten when its text really changes, and everything after
    # "@echo off" is ONE line: cmd has read the whole line before the update starts, so a rewrite can't break it.
    $batText = "@echo off`r`ntitle GTAVI KhmerSub by MonyX - Check for updates & powershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0KhmerSub-by-MonyX\update.ps1`" & echo. & pause & exit /b`r`n"
    $batNow = if (Test-Path $UpdBat) { [IO.File]::ReadAllText($UpdBat) } else { $null }
    if ($batNow -ne $batText) { [IO.File]::WriteAllText($UpdBat, $batText, [Text.Encoding]::ASCII) }
    Say "Added 'KhmerSub Update.bat' to the mods folder: double-click it any time to check for a new version."
} catch { Say "Could not add the update button: $_" Yellow }

Write-Progress -Activity $Title -Completed
Write-Host ("`r  [100%]  Done!".PadRight(110)) -ForegroundColor Green
$min = [math]::Round(((Get-Date) - $t0).TotalMinutes, 1)
Say "DONE in $min minutes. Start the game with Vodka Launcher and choose KHMER in the language settings." Green
Say "Found a wrong or strange translation? Tell us on Telegram: $Telegram" Yellow
Popup "Installed!`n`nStart the game with Vodka Launcher and choose KHMER in the language settings.`n(English and the other languages are unchanged.)`n`nTo check for updates later, double-click 'KhmerSub Update.bat' in your mods folder.`n`nPress OK to open our Telegram group: report wrong translations, suggest better Khmer words, and get news about updates."
if (-not $NoPopup) { try { Start-Process $Telegram } catch { Say "Open this link to join us: $Telegram" Yellow } }
