#  GTAVI KhmerSub by MonyX (Fan-Made) V4.1 - installer / uninstaller (started by "Install Khmer.bat" / "Uninstall Khmer.bat")
#  Uses only Windows PowerShell + the bundled vicerpf. Never changes the game folder; writes only into the
#  Vodka Launcher "mods" folder (the same way any vicerpf mod is installed).
param([ValidateSet("install", "uninstall", "buildonly")][string]$Mode = "install", [string]$OutDir = "", [switch]$NoPopup, [string]$GamePath = "", [string]$ModsPath = "")
$ErrorActionPreference = "Stop"
$Files = $PSScriptRoot
$Root  = Split-Path $Files -Parent
$V     = Join-Path $Files "vicerpf\vicerpf.exe"
$Log   = Join-Path $Root "install_log.txt"
$Work  = Join-Path $env:TEMP "GTA6_Khmer_work"
Add-Type -AssemblyName System.Windows.Forms

function Say($m, $color = "Gray") { Write-Host $m -ForegroundColor $color; Add-Content $Log ("{0}  {1}" -f (Get-Date -Format "HH:mm:ss"), $m) -Encoding utf8 }
function Popup($km, $en, $icon = "Information") {
    if ($NoPopup) { return }
    [void][System.Windows.Forms.MessageBox]::Show("$km`n`n$en", "GTAVI KhmerSub by MonyX (Fan-Made)", "OK", $icon)
}
function Fail($km, $en) { Say "ERROR: $en" Red; Popup $km $en "Error"; exit 1 }
function Pick($desc) {
    $d = New-Object System.Windows.Forms.FolderBrowserDialog; $d.Description = $desc
    if ($d.ShowDialog() -eq "OK") { return $d.SelectedPath } else { return $null }
}
function Vice([string[]]$a) {
    # vicerpf prints progress "note:" lines on stderr: that's not an error, only its exit code counts
    $old = $ErrorActionPreference; $ErrorActionPreference = "Continue"
    $out = & $V @a 2>&1 | ForEach-Object { "$_" } | Out-String
    $code = $LASTEXITCODE; $ErrorActionPreference = $old
    Add-Content $Log $out -Encoding utf8
    if ($code -ne 0) { throw "vicerpf failed ($code): $($a[0..3] -join ' ')" }
    return $out
}
trap {
    Say "ERROR: $_" Red
    Popup "មានបញ្ហាកើតឡើង។ សូមមើល install_log.txt (ហ្គេមរបស់អ្នកមិនត្រូវបានប៉ះពាល់ទេ)។" "Something went wrong. See install_log.txt (your game folder was not changed)." "Error"
    exit 1
}

Set-Content $Log "" -Encoding utf8
Write-Host ""
Write-Host "  ==========================================" -ForegroundColor Cyan
Write-Host "    GTAVI KhmerSub by MonyX (Fan-Made)  V4.1  ($Mode)" -ForegroundColor Cyan
Write-Host "  ==========================================" -ForegroundColor Cyan
Write-Host ""

# ---------- 1. the player chooses the two folders (nothing is searched automatically) ----------
$game = $GamePath; $mods = $ModsPath
if (-not $game) {
    Popup "ជំហានទី 1 នៃ 2៖ សូមជ្រើសថត game របស់ GTA VI (ថតដែលមានឯកសារ game_scarlett_master.exe)។" "Step 1 of 2: choose your GTA VI 'game' folder (the folder that has game_scarlett_master.exe)."
    for ($try = 1; $try -le 3 -and -not $game; $try++) {
        $p = Pick "Step 1 of 2: choose the GTA VI 'game' folder (it has game_scarlett_master.exe) / ជ្រើសថត game របស់ GTA VI"
        if (-not $p) { Fail "បានបោះបង់។ មិនបានប្តូរអ្វីទេ។" "Cancelled. Nothing was changed." }
        if (Test-Path (Join-Path $p "game_scarlett_master.exe")) { $game = $p }
        else { Popup "ថតនេះមិនមាន game_scarlett_master.exe ទេ។ សូមជ្រើសម្ដងទៀត។" "That folder has no game_scarlett_master.exe. Please choose again." "Warning" }
    }
    if (-not $game) { Fail "រកមិនឃើញថតហ្គេមទេ។ មិនបានប្តូរអ្វីទេ។" "No valid game folder chosen. Nothing was changed." }
}
if (-not $mods) {
    Popup "ជំហានទី 2 នៃ 2៖ សូមជ្រើសថត mods នៅក្នុងថត Vodka Launcher។" "Step 2 of 2: choose the 'mods' folder inside your Vodka Launcher folder."
    for ($try = 1; $try -le 3 -and -not $mods; $try++) {
        $p = Pick "Step 2 of 2: choose Vodka Launcher's 'mods' folder / ជ្រើសថត mods របស់ Vodka Launcher"
        if (-not $p) { Fail "បានបោះបង់។ មិនបានប្តូរអ្វីទេ។" "Cancelled. Nothing was changed." }
        if ((Split-Path $p -Leaf) -ieq "mods") { $mods = $p }
        else { Popup "សូមជ្រើសថតដែលមានឈ្មោះ mods (នៅក្នុងថត Vodka Launcher)។" "Please choose the folder named 'mods' (inside the Vodka Launcher folder)." "Warning" }
    }
    if (-not $mods) { Fail "រកមិនឃើញថត mods ទេ។ មិនបានប្តូរអ្វីទេ។" "No valid mods folder chosen. Nothing was changed." }
}
Say "Game folder : $game"
Say "Mods folder : $mods"

# ---------- 2. the game must be closed ----------
if ($Mode -ne "buildonly" -and (Get-Process | Where-Object { $_.ProcessName -match '^(vodka|game_scarlett_master)$' })) {
    Fail "សូមបិទហ្គេម និង Vodka Launcher សិន រួចចុចម្ដងទៀត។" "Please close the game AND Vodka Launcher first, then run this again."
}

# ---------- uninstall ----------
if ($Mode -eq "uninstall") {
    Say "Removing the Khmer translation ..." Cyan
    $list = Vice @("--layer", "vodka", "mod", "list", "--mods", $mods)
    if ($list -notmatch "KhmerNative") { Popup "មិនមានការបកប្រែខ្មែរដំឡើងទេ។" "The Khmer translation is not installed."; exit 0 }
    Vice @("--layer", "vodka", "mod", "uninstall", $game, "KhmerNative", "--mods", $mods) | Out-Null
    Say "Removed. The game is back to normal." Green
    Popup "បានលុបរួចរាល់ ✅ ហ្គេមត្រឡប់ទៅដូចដើមវិញ។" "Removed ✅ The game is back to normal."
    exit 0
}

# ---------- 3. space ----------
$free = [math]::Round((Get-PSDrive ($mods.Substring(0, 1))).Free / 1GB, 1)
$have = 0; $r = Join-Path $mods "rpf"
if (Test-Path $r) { $have = [math]::Round(((Get-ChildItem $r -Recurse -File | Measure-Object Length -Sum).Sum) / 1GB, 1) }
$need = [math]::Max(5, 25 - $have)
Say "Free space on drive $($mods.Substring(0,1)): $free GB (needs about $need GB)"
if ($Mode -ne "buildonly" -and $free -lt $need) {
    Fail "ទំហំថាសមិនគ្រប់ទេ៖ ត្រូវការប្រហែល $need GB ទំនេរ (មានតែ $free GB)។" "Not enough disk space: about $need GB free is needed on drive $($mods.Substring(0,1)): (you have $free GB)."
}

# ---------- 4. read the player's own game text ----------
$t0 = Get-Date
if (Test-Path $Work) { Remove-Item $Work -Recurse -Force }
New-Item -ItemType Directory -Force (Join-Path $Work "bases") | Out-Null
Add-Type -Path (Join-Path $Files "KhmerBuilder.cs")
$parts = @(
    @("lang_en",  "data.rpf/8410e9bb60b98d7e.rpf"), @("lang_it",  "data.rpf/171e842fc8904b0a.rpf"), @("lang_pl", "data.rpf/7d7a577c510459de.rpf"),
    @("story_en", "pack/story000/story000.rpf/4c1f373f979f756c.rpf"), @("story_it", "pack/story000/story000.rpf/8fefaa5512dd40a1.rpf"),
    @("mg_en",    "pack/shared_minigame000/shared_minigame000.rpf/01ef8ac24f7008a2.rpf"), @("mg_it", "pack/shared_minigame000/shared_minigame000.rpf/ba05beec8fb102d7.rpf"))
$i = 0
foreach ($p in $parts) {
    $i++; Say "Reading your game's text ($i of $($parts.Count)) ..." Cyan
    try { Vice @("convert", "$game\$($p[1])", "-o", (Join-Path $Work $p[0])) | Out-Null }
    catch { Fail "អានអត្ថបទហ្គេមមិនបានទេ។ ការបកប្រែនេះសម្រាប់តែហ្គេមកំណែ 1.0.2.1 ប៉ុណ្ណោះ។" "Could not read the game text. This translation is only for game build 1.0.2.1 (see install_log.txt)." }
}
Say "Reading the fonts and start-up tables ..." Cyan
foreach ($line in Get-Content (Join-Path $Files "mod_plan.txt") -Encoding utf8) {
    $f = $line -split "`t"
    if ($f[0] -eq "patch") {   # base = the player's own original(s), joined in order (Italian, then English)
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
}

# ---------- 5. build the mod ----------
Say "Putting the Khmer in (about 1-3 minutes) ..." Cyan
$mod = if ($OutDir) { $OutDir } else { Join-Path $Work "KhmerNative" }
if (Test-Path $mod) { Remove-Item $mod -Recurse -Force }
try { $rep = [KhmerBuilder]::Build($Files, $Work, $mod); Say $rep }
catch {
    $msg = $_.Exception.InnerException.Message; if (-not $msg) { $msg = $_.Exception.Message }
    Add-Content $Log $msg -Encoding utf8
    if ($msg -match "GAME_VERSION") { Fail "ហ្គេមរបស់អ្នកមិនមែនកំណែ 1.0.2.1 ដែលការបកប្រែនេះធ្វើសម្រាប់ទេ។ មិនបានប្តូរអ្វីទេ។" "Your game is not build 1.0.2.1, which this translation was made for. Nothing was changed." }
    Fail "បង្កើត mod មិនបានទេ។ សូមមើល install_log.txt" "Building the mod failed. See install_log.txt"
}
if ($Mode -eq "buildonly") { Say "Build only: mod written to $mod" Green; exit 0 }
Vice @("mod", "check", $game, $mod) | Out-Null

# ---------- 6. install ----------
$loader = Join-Path $mods "vicerpf_mods.dll"
if (-not (Test-Path $loader)) { Copy-Item (Join-Path $Files "vicerpf\vicerpf_mods.dll") $loader; Say "Added the mod loader (vicerpf_mods.dll) to the mods folder." }
Say "Installing into the game (about 1-2 minutes, the big story archive takes the longest) ..." Cyan
Vice @("--layer", "vodka", "mod", "install", $game, $mod, "--mods", $mods) | Out-Null
Remove-Item $Work -Recurse -Force -ErrorAction SilentlyContinue
$min = [math]::Round(((Get-Date) - $t0).TotalMinutes, 1)
Say "DONE in $min minutes. Start the game with Vodka Launcher and choose KHMER in the language settings." Green
Popup "ដំឡើងរួចរាល់ ✅`nបើកហ្គេមតាម Vodka Launcher ហើយជ្រើសភាសា Khmer ក្នុងការកំណត់ភាសា។`n(English និងភាសាផ្សេងទៀតនៅដដែល)" "Installed ✅`nStart the game with Vodka Launcher and choose KHMER in the language settings.`n(English and the other languages are unchanged)"
