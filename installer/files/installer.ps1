#  GTAVI KhmerSub by MonyX (Fan-Made) V5.5 - installer / uninstaller (started by "Install Khmer.bat" / "Uninstall Khmer.bat",
#  by "KhmerSub Update.bat" through update.ps1, or by "KhmerSub Uninstall.bat" in the mods folder)
#  New in V5.5: permanent uninstall button, one-install-at-a-time lock, interrupted-install detection and repair,
#  a check of the finished archives before "Installed!", Khmer + English popups (files\ui_text.json), clearer errors.
#  Uses only Windows PowerShell + the bundled vicerpf. Never changes the game folder; writes only into the
#  launcher's "mods" folder (Vodka Launcher, Vodka Continued, Larp More Better, Amer or Suspect), the same way any vicerpf mod is installed.
#  Vodka Continued uses the same layer and the official loader as Vodka; its mods folder is taken from its own settings when set.
#  Amer and Suspect (Classic engine) run the game like Larp More Better: the larp layer and the fixed loader.
#  Amer keeps mods next to AmerLauncher.exe; Suspect keeps them in %LOCALAPPDATA%\Suspect\mods.
#  -Mode detect: only finds the folders and the launcher, prints them and stops (changes nothing).
param([ValidateSet("install", "uninstall", "buildonly", "detect")][string]$Mode = "install", [string]$OutDir = "", [switch]$NoPopup,
      [string]$GamePath = "", [string]$ModsPath = "", [ValidateSet("", "vodka", "lmb", "vc", "amer", "suspect")][string]$Launcher = "")
$ErrorActionPreference = "Stop"
$Version  = "5.5"
$Telegram = "https://t.me/MonyXMod"
$Title    = "GTAVI KhmerSub by MonyX (Fan-Made) V$Version"
$Files = $PSScriptRoot
$Root  = Split-Path $Files -Parent
$V     = Join-Path $Files "vicerpf\vicerpf.exe"
$Log   = Join-Path $Root "install_log.txt"
$Work  = Join-Path $env:TEMP "GTA6_Khmer_work"
# the processes that must be closed: the game, Vodka Launcher, Vodka Continued, Larp More Better, Amer, Suspect
$Running = '^(game_scarlett_master|vodka|vodka-launcher|vodka-continued|vodka-continued-launcher|larp|larp-znver5|larp-launcher|larp-legacy|AmerLauncher|VIctory-Suspect-Launcher|suspect-classic|suspect-native)$'
# mod loader (vicerpf_mods.dll): Vodka keeps the official one; Larp More Better needs the fixed one in files\vicerpf_lmb
$LoaderLmb      = "39190B3967BEC69647668C91B07DD0522635B200FFD734111493365D3E8DB585"   # v0.2.6 + PR #1 (DarthPotato), unofficial
$LoaderOfficial = @("2726FCC232BED54659B34A2B39702D8CA5A6CBFEB3DDFAEE63C2ECF7B0229473",       # official, shipped since V3
                    "345C13D16087F68435574A35525FAD9B110B6DB51BBCFE0513BC300C277DF789")       # official v0.2.5
$LNames = @{ vodka = "Vodka Launcher"; lmb = "Larp More Better"; vc = "Vodka Continued"; amer = "Amer"; suspect = "Suspect" }
$LarpKinds = @("lmb", "amer", "suspect")   # these use the larp layer and the fixed loader in files\vicerpf_lmb
function Layer-Of($k) { if ($LarpKinds -contains $k) { "larp" } else { "vodka" } }
$SuspectMods = Join-Path $env:LOCALAPPDATA "Suspect\mods"   # Suspect's own mods folder (its launcher can't move it)
$LauncherExes = @("vodka.exe", "vodka-launcher.exe", "larp-launcher.exe", "vodka-continued*.exe", "AmerLauncher.exe", "VIctory-Suspect-Launcher.exe")
# Vodka Continued (a fork of Vodka) keeps its settings in the same place as Vodka; "modsDir" there can point to ANY folder
$VcConfig = Join-Path $env:APPDATA "app.skuza.vodka\launcher-config.json"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

function Say($m, $color = "Gray") { Write-Host $m -ForegroundColor $color; Add-Content $Log ("{0}  {1}" -f (Get-Date -Format "HH:mm:ss"), $m) -Encoding utf8 }
function OnTop {   # an invisible always-on-top owner, so popups never open hidden behind the console window
    $f = New-Object System.Windows.Forms.Form
    $f.TopMost = $true; $f.ShowInTaskbar = $false; $f.StartPosition = "CenterScreen"; $f.Opacity = 0; $f.Size = New-Object System.Drawing.Size(1, 1)
    $f.Show(); $f.Activate(); return $f
}
# Our own popup window: the Windows MessageBox can't make its font bigger, and Khmer in it is too small to read.
# Khmer (Khmer UI, else Leelawadee UI; 10 pt, chosen by MonyX) on top, English 9 pt below; scrolls when it is taller than the screen,
# the buttons always stay visible. If this window can't open for any reason, the normal MessageBox is used.
$script:KmPt = 10; $script:EnPt = 9   # 9 pt Segoe UI = the normal Windows popup text
try { [System.Windows.Forms.Application]::EnableVisualStyles() } catch { }   # normal Windows 10/11 buttons, not the old grey ones
function Show-Box($msg, $buttons, $icon) {
    try { [void][Win32Dpi]::SetProcessDPIAware() } catch { try { Add-Type 'using System.Runtime.InteropServices; public class Win32Dpi { [DllImport("user32.dll")] public static extern bool SetProcessDPIAware(); }'; [void][Win32Dpi]::SetProcessDPIAware() } catch { } }
    $sep = "`n`n-----`n`n"; $i = $msg.IndexOf($sep)
    $km = if ($i -ge 0) { $msg.Substring(0, $i) } else { "" }; $en = if ($i -ge 0) { $msg.Substring($i + $sep.Length) } else { $msg }
    $f = New-Object System.Windows.Forms.Form
    $g = $f.CreateGraphics(); $s = $g.DpiX / 96.0; $g.Dispose()
    $f.Text = $Title; $f.TopMost = $true; $f.StartPosition = "CenterScreen"; $f.FormBorderStyle = "FixedDialog"
    $f.MaximizeBox = $false; $f.MinimizeBox = $false; $f.ShowIcon = $false; $f.BackColor = [System.Drawing.SystemColors]::Window; $f.AutoScaleMode = "None"
    $W = [int](480 * $s); $pad = [int](14 * $s)
    $kf = New-Object System.Drawing.Font("Khmer UI", [single]$script:KmPt)
    if ($kf.Name -ne "Khmer UI") { $kf.Dispose(); $kf = New-Object System.Drawing.Font("Leelawadee UI", [single]$script:KmPt) }
    $ef = New-Object System.Drawing.Font("Segoe UI", [single]$script:EnPt)
    $body = New-Object System.Windows.Forms.Panel; $body.Dock = "Fill"; $body.AutoScroll = $true
    $ico = switch ($icon) { "Error" { [System.Drawing.SystemIcons]::Error } "Warning" { [System.Drawing.SystemIcons]::Warning } "Question" { [System.Drawing.SystemIcons]::Question } default { [System.Drawing.SystemIcons]::Information } }
    $pb = New-Object System.Windows.Forms.PictureBox; $pb.Image = $ico.ToBitmap(); $pb.SizeMode = "StretchImage"
    $isz = [int](32 * $s); $pb.SetBounds($pad, $pad, $isz, $isz); $body.Controls.Add($pb)
    $x = $pad * 2 + $isz; $tw = $W - $x - $pad - [int](20 * $s); $y = $pad
    foreach ($part in @(@($km, $kf, [System.Drawing.Color]::Black), @($en, $ef, [System.Drawing.Color]::FromArgb(60, 60, 60)))) {
        if (-not $part[0]) { continue }
        $l = New-Object System.Windows.Forms.Label; $l.Text = $part[0]; $l.Font = $part[1]; $l.ForeColor = $part[2]
        $l.UseMnemonic = $false; $l.AutoSize = $true; $l.MaximumSize = New-Object System.Drawing.Size($tw, 0); $l.Location = New-Object System.Drawing.Point($x, $y)
        $body.Controls.Add($l); $y += $l.PreferredSize.Height + $pad
        if ($part[1] -eq $kf -and $en) {   # a thin line between the Khmer and the English
            $ln = New-Object System.Windows.Forms.Label; $ln.BorderStyle = "Fixed3D"; $ln.AutoSize = $false; $ln.SetBounds($x, $y - [int]($pad / 2), $tw, 2); $body.Controls.Add($ln)
        }
    }
    $bar = New-Object System.Windows.Forms.FlowLayoutPanel; $bar.Dock = "Bottom"; $bar.FlowDirection = "RightToLeft"; $bar.Height = [int](46 * $s)
    $bar.BackColor = [System.Drawing.SystemColors]::Control; $bar.Padding = New-Object System.Windows.Forms.Padding([int](8 * $s))
    $names = [string[]]$(if ($buttons -eq "YesNo") { "No", "Yes" } else { "OK" })   # right to left: Yes ends up left of No
    foreach ($b in $names) {
        $bt = New-Object System.Windows.Forms.Button; $bt.Text = $b; $bt.DialogResult = [System.Windows.Forms.DialogResult]$b; $bt.Font = $ef
        $bt.Size = New-Object System.Drawing.Size([int](88 * $s), [int](28 * $s)); $bt.UseVisualStyleBackColor = $true; $bar.Controls.Add($bt)
        if ($b -eq "OK" -or $b -eq "Yes") { $f.AcceptButton = $bt }; if ($b -eq "No" -or ($b -eq "OK" -and $buttons -ne "OKStart")) { $f.CancelButton = $bt }
    }
    if ($buttons -eq "OKStart") {   # "Ready to install": only OK starts; X or Esc = cancel
        $f.KeyPreview = $true; $f.Add_KeyDown({ if ($_.KeyCode -eq "Escape") { $f.DialogResult = "Cancel" } })
    }
    $f.Controls.Add($body); $f.Controls.Add($bar)
    $maxH = [int]([System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea.Height * 0.9) - [int](40 * $s)
    $f.ClientSize = New-Object System.Drawing.Size($W, [math]::Min($y + $bar.Height, $maxH))
    $f.Add_Shown({ $f.Activate() })
    try { $r = $f.ShowDialog() } finally { $f.Dispose(); $kf.Dispose(); $ef.Dispose() }
    if ($buttons -eq "YesNo") { return ($r -eq "Yes") }; if ($buttons -eq "OKStart") { return ($r -eq "OK") }; return $true
}
function Ready($msg) {   # the last popup before the install starts: $false when the player closed it with X or Esc
    if ($NoPopup) { return $true }
    try { return [bool](Show-Box $msg "OKStart" "Information") } catch { }
    $o = OnTop; try { return ([System.Windows.Forms.MessageBox]::Show($o, $msg, $Title, "OKCancel", "Information") -eq "OK") } finally { $o.Dispose() }
}
function Popup($msg, $icon = "Information") {
    if ($NoPopup) { return }
    try { [void](Show-Box $msg "OK" $icon); return } catch { }
    $o = OnTop; try { [void][System.Windows.Forms.MessageBox]::Show($o, $msg, $Title, "OK", $icon) } finally { $o.Dispose() }
}
function Ask($msg) {   # Yes / No question; with -NoPopup the answer is always Yes
    if ($NoPopup) { return $true }
    try { return [bool](Show-Box $msg "YesNo" "Question") } catch { }
    $o = OnTop; try { return ([System.Windows.Forms.MessageBox]::Show($o, $msg, $Title, "YesNo", "Question") -eq "Yes") } finally { $o.Dispose() }
}
# Khmer + English popup text: files\ui_text.json (UTF-8) holds { key: { "en": ..., "km": ... } }. The console stays
# English (the Windows console can't shape Khmer); popups show the Khmer first, then the English.
$UiText = @{}
try { $j = [IO.File]::ReadAllText((Join-Path $Files "ui_text.json"), [Text.Encoding]::UTF8) | ConvertFrom-Json; foreach ($q in $j.PSObject.Properties) { $UiText[$q.Name] = $q.Value } } catch { }
function KM($key, $x = "", $y = "") {   # the Khmer for one key, {X}/{Y} filled in ("" when there is none)
    $km = ""; if ($UiText.ContainsKey($key) -and $UiText[$key].km) { $km = [string]$UiText[$key].km }
    return $km.Replace("{X}", [string]$x).Replace("{Y}", [string]$y)
}
function T($key, $en, $x = "", $y = "") {   # English text (from the script) + its Khmer (from ui_text.json) when there is one
    $km = KM $key $x $y
    if ($km) { return "$km`n`n-----`n`n$en" }; return $en
}
function T-Many($parts) {   # several keys in one popup: all the Khmer first, then all the English
    $k = @(); $e = @()
    foreach ($p in $parts) { if (-not $p) { continue }; $m = KM $p[0] $p[2]; if ($m) { $k += $m }; $e += $p[1] }
    if ($k.Count) { return ($k -join "`n`n") + "`n`n-----`n`n" + ($e -join "`n`n") }; return ($e -join "`n`n")
}
$script:Stage = "prepare"   # prepare = nothing changed yet | commit = writing the game archives | done
function Fail($msg, $key = "") { Write-Host ""; Say "ERROR: $msg" Red; Popup $(if ($key) { T $key $msg } else { $msg }) "Error"; exit 1 }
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
    if ($script:Stage -eq "commit" -and $Mode -eq "uninstall") {
        $m = "Removing the Khmer did not finish. Run 'KhmerSub Uninstall.bat' again. Your saves and your game folder were not touched. (Details: install_log.txt)"
        Say $m Red; Popup (T "failed_uninstall" $m) "Error"
    } elseif ($script:Stage -eq "commit") {
        $m = "The install stopped while writing the game archives. Run Install Khmer.bat again to repair it. Your saves and your game folder were not touched. (Details: install_log.txt)"
        Say $m Red; Popup (T "failed_commit" $m) "Error"
    } else {
        $m = "Something went wrong before anything was changed. Nothing was changed. Details are in install_log.txt."
        Say $m Red; Popup (T "failed_safe" $m) "Error"
    }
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
function Get-VcMods($dir) {
    # Vodka Continued's own setting: only used when that setting belongs to the vodka-continued.exe in $dir
    try {
        if (-not (Test-Path $VcConfig)) { return $null }
        $cfg = Get-Content $VcConfig -Raw -Encoding utf8 | ConvertFrom-Json
        $exe = [string]$cfg.paths.larpExe; $md = [string]$cfg.paths.modsDir
        if (-not $exe -or -not $md -or -not (Test-Path $md -PathType Container)) { return $null }
        if ((Split-Path $exe -Parent).TrimEnd('\') -ine $dir.TrimEnd('\')) { return $null }
        return (Resolve-Path $md).Path
    } catch { return $null }
}
function Find-Mods($p) {
    if (-not $p -or -not (Test-Path $p)) { return $null }
    if ((Split-Path $p -Leaf) -ieq "mods") { return (Resolve-Path $p).Path }
    # Vodka Continued: its settings say where it loads mods from (that can be another launcher's mods folder)
    $vc = Get-ChildItem $p -Recurse -Depth 2 -Filter "vodka-continued*.exe" -File -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($vc) {
        $vcDir = $vc.DirectoryName
        $others = @(@(Get-ChildItem $p -Recurse -Depth 2 -Include $LauncherExes -File -ErrorAction SilentlyContinue) |
                    ForEach-Object { $_.DirectoryName } | Sort-Object -Unique)
        if ($others.Count -gt 1) { $script:MultiFound = $others; return $null }   # more than one launcher in here: the player must pick one
        $set = Get-VcMods $vcDir
        if ($set -and $set -ine (Join-Path $vcDir "mods")) {
            # whose mods folder is it? Larp More Better's needs another layer and loader: that mix is not supported
            $owner = Find-Launcher $set
            if ($LarpKinds -contains $owner) {
                Fail "Vodka Continued's settings load mods from a $($LNames[$owner]) folder:`n$set`n`nThat mix is not supported. Set Vodka Continued's mods folder to its own folder or to Vodka Launcher's, or choose the $($LNames[$owner]) folder instead. Nothing was changed."
            }
            $act = if ($Mode -eq "uninstall") { "Remove the Khmer from that mods folder?" } else { "Install the Khmer into that mods folder?" }
            $shared = if ($owner -eq "vodka") { "`n`nThis folder is also Vodka Launcher's mods folder: one install gives Khmer to BOTH Vodka Launcher and Vodka Continued, and uninstalling removes it from both." } else { "" }
            if (Ask "Vodka Continued was found in:`n$vcDir`n`nIts settings load mods from:`n$set$shared`n`n$act`n`nYes = that folder (recommended)`nNo = a 'mods' folder next to Vodka Continued") {
                if ($owner -ne "both") { $script:ForceKind = "vc" }   # "both": the normal launcher question decides
                Say "Vodka Continued loads mods from $set (its own setting)."
                if ($shared) { Say "This mods folder is shared with Vodka Launcher: the Khmer works in both, and uninstall removes it from both." Yellow }
                return $set
            }
        }
        $m = Join-Path $vcDir "mods"
        if (-not (Test-Path $m)) { New-Item -ItemType Directory $m | Out-Null; Say "Made the 'mods' folder next to $($vc.Name)." }
        $script:ForceKind = "vc"; return $m
    }
    # Amer (mods next to AmerLauncher.exe) and Suspect (mods always in %LOCALAPPDATA%\Suspect\mods)
    $as = @(Get-ChildItem $p -Recurse -Depth 2 -Include "AmerLauncher.exe", "VIctory-Suspect-Launcher.exe" -File -ErrorAction SilentlyContinue)
    if ($as.Count) {
        $dirs = @(@(Get-ChildItem $p -Recurse -Depth 2 -Include $LauncherExes -File -ErrorAction SilentlyContinue) | ForEach-Object { $_.FullName } | Sort-Object -Unique)
        if ($dirs.Count -gt 1) { $script:MultiFound = $dirs; return $null }   # more than one launcher in here: the player must pick one
        $e = $as[0]
        if ($e.Name -ieq "AmerLauncher.exe") {
            $m = Join-Path $e.DirectoryName "mods"
            if (-not (Test-Path $m)) { New-Item -ItemType Directory $m | Out-Null; Say "Made the 'mods' folder next to $($e.Name)." }
            $script:ForceKind = "amer"; return $m
        }
        if (-not (Test-Path (Split-Path $SuspectMods -Parent))) {
            Fail "Suspect was found in:`n$($e.DirectoryName)`n`nbut it has not been started yet. Start Suspect once and let it finish preparing, then run this again. Nothing was changed."
        }
        if (-not (Test-Path $SuspectMods)) { New-Item -ItemType Directory $SuspectMods | Out-Null; Say "Made Suspect's 'mods' folder." }
        Say "Suspect keeps its mods in its own folder: $SuspectMods"
        $script:ForceKind = "suspect"; return $SuspectMods
    }
    if (Test-Path (Join-Path $p "mods") -PathType Container) { return (Join-Path (Resolve-Path $p).Path "mods") }
    $all = @(@(Get-ChildItem $p -Recurse -Depth 2 -Filter "vodka*.exe" -File -ErrorAction SilentlyContinue) +
             @(Get-ChildItem $p -Recurse -Depth 2 -Filter "larp-launcher.exe" -File -ErrorAction SilentlyContinue))
    $dirs = @($all | ForEach-Object { $_.DirectoryName } | Sort-Object -Unique)
    if ($dirs.Count -gt 1) { $script:MultiFound = $dirs; return $null }   # more than one launcher in here: the player must pick one
    $exe = $all | Select-Object -First 1
    if ($exe) {
        $m = Join-Path $exe.DirectoryName "mods"
        if (-not (Test-Path $m)) { New-Item -ItemType Directory $m | Out-Null; Say "Made the 'mods' folder next to $($exe.Name)." }
        return $m
    }
    $hit = Get-ChildItem $p -Recurse -Depth 2 -Directory -Filter "mods" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($hit) { return $hit.FullName }; return $null
}
function Find-Launcher($mods) {
    # looks only at the folder that holds "mods": vodka.exe / vodka-launcher.exe = Vodka,
    # vodka-continued.exe / vodka-continued-launcher.exe = Vodka Continued, larp-launcher.exe = Larp More Better
    $top = Split-Path $mods -Parent
    $v = (Test-Path (Join-Path $top "vodka.exe")) -or (Test-Path (Join-Path $top "vodka-launcher.exe"))
    $c = (Test-Path (Join-Path $top "vodka-continued.exe")) -or (Test-Path (Join-Path $top "vodka-continued-launcher.exe"))
    $l = Test-Path (Join-Path $top "larp-launcher.exe")
    $a = Test-Path (Join-Path $top "AmerLauncher.exe")
    $s = $top.TrimEnd('\') -ieq (Split-Path $SuspectMods -Parent).TrimEnd('\')   # Suspect: %LOCALAPPDATA%\Suspect\mods
    $n = @($v, $c, $l, $a, $s | Where-Object { $_ }).Count
    if ($n -gt 1) { return "both" }; if ($v) { return "vodka" }; if ($c) { return "vc" }; if ($l) { return "lmb" }
    if ($a) { return "amer" }; if ($s) { return "suspect" }; return "none"
}
# ---------- 0. one KhmerSub install / uninstall at a time (they share %TEMP%\GTA6_Khmer_work and the mods folder) ----------
# A named mutex: Windows frees it by itself when this window closes or the PC restarts, so it can never get stuck.
# Checked BEFORE the log is reset, so a second window never wipes the running one's install_log.txt.
if ($Mode -ne "detect") {
    $script:Mtx = New-Object System.Threading.Mutex($false, "Local\GTAVI_KhmerSub_Installer")
    $got = $false
    try { $got = $script:Mtx.WaitOne(0) } catch [System.Threading.AbandonedMutexException] { $got = $true }   # the last one was killed: ours now
    if (-not $got) {
        $m = "Another KhmerSub install or uninstall is already running. Wait until it finishes, then try again. Nothing was changed."
        Write-Host ""; Write-Host "  ERROR: $m" -ForegroundColor Red; Popup (T "busy" $m) "Error"; exit 3
    }
}
Set-Content $Log "" -Encoding utf8
Write-Host ""
Write-Host "  ==========================================================" -ForegroundColor Cyan
Write-Host "    $Title  ($Mode)" -ForegroundColor Cyan
Write-Host "    Join us on Telegram: $Telegram" -ForegroundColor Cyan
Write-Host "  ==========================================================" -ForegroundColor Cyan
Write-Host ""

# "%~dp0." from the mods-folder buttons, trailing backslashes, relative paths: always one clean full path
if ($ModsPath -and (Test-Path $ModsPath)) { $ModsPath = [IO.Path]::GetFullPath($ModsPath).TrimEnd('\') }

# ---------- 1. the two folders ----------
$game = $null; $mods = $null; $picked = $false
if ($GamePath) { $game = Find-Game $GamePath; if (-not $game) { Fail "No GTA VI game found in $GamePath. Nothing was changed." } }
$script:MultiFound = $null; $script:ForceKind = $null
function Multi-Text { "More than one launcher was found:`n" + (($script:MultiFound | ForEach-Object { "  $_" }) -join "`n") + "`n`nPlease choose the launcher folder itself (only ONE of: Vodka Launcher, Vodka Continued, Larp More Better, Amer, Suspect)." }
if ($ModsPath) {
    $mods = Find-Mods $ModsPath
    if (-not $mods -and $script:MultiFound) { Fail ((Multi-Text) + " Nothing was changed.") }
    if (-not $mods) { Fail "No launcher 'mods' folder found in $ModsPath. Nothing was changed." "no_launcher" }
    # the game folder saved by the last install (the mods-folder buttons and the updater don't ask again)
    if (-not $game) {
        $gp = Join-Path $mods "KhmerSub-by-MonyX\game_path.txt"
        if (Test-Path $gp) { $g0 = (Get-Content $gp -TotalCount 1 -Encoding utf8).Trim(); $game = Find-Game $g0; if ($game) { Say "Game folder saved by the last install: $game" } }
    }
}
if (-not $game) {
    Popup (T "step1" "Step 1 of 2: choose the folder where GTA VI is installed.`n`nAny folder that contains the game is fine, for example:`nC:\Games\Grand Theft Auto VI`n`nThe installer finds the game inside it by itself.")
    for ($try = 1; $try -le 3 -and -not $game; $try++) {
        $p = Pick "Step 1 of 2: choose your GTA VI folder (for example C:\Games\Grand Theft Auto VI)"
        if (-not $p) { Fail "Cancelled. Nothing was changed." "cancelled" }
        Write-Host "  Looking for GTA VI in $p ..." -ForegroundColor DarkGray
        $game = Find-Game $p
        if (-not $game) { Popup ((T "no_game" "GTA VI was not found in this folder. Please choose the folder where GTA VI is installed.") + "`n`n$p`n(Looking for game_scarlett_master.exe.)") "Warning" }
    }
    if (-not $game) { Fail "No GTA VI game folder found. Nothing was changed." "no_game" }
}
if (-not $mods) {
    Popup (T "step2" "Step 2 of 2: choose your launcher folder: Vodka Launcher, Vodka Continued, Larp More Better, Amer or Suspect.`n`nFor example:`nC:\Games\Vodka Launcher`nC:\Games\Vodka Continued`nC:\Games\Larp More Better`nC:\Games\Amer`nC:\Games\Suspect`n`nThe installer finds its 'mods' folder by itself.")
    for ($try = 1; $try -le 3 -and -not $mods; $try++) {
        $p = Pick "Step 2 of 2: choose your launcher folder (for example C:\Games\Vodka Continued, C:\Games\Larp More Better, C:\Games\Amer or C:\Games\Suspect)"
        if (-not $p) { Fail "Cancelled. Nothing was changed." "cancelled" }
        $script:MultiFound = $null; $script:ForceKind = $null; $mods = Find-Mods $p
        if (-not $mods -and $script:MultiFound) { Say ((Multi-Text) -replace "`n", " ") Yellow; Popup (Multi-Text) "Warning"; continue }
        if (-not $mods) { Popup ((T "no_launcher" "No launcher was found in this folder. Please choose the Vodka Launcher, Vodka Continued, Larp More Better, Amer or Suspect folder (the one with the launcher .exe or a 'mods' folder).") + "`n`n$p") "Warning" }
    }
    if (-not $mods) { Fail "No launcher 'mods' folder found. Nothing was changed." "no_launcher" }
    $picked = $true
}
Say "Game folder : $game"
Say "Mods folder : $mods"
$Upd = Join-Path $mods "KhmerSub-by-MonyX"; $UpdBat = Join-Path $mods "KhmerSub Update.bat"; $UnBat = Join-Path $mods "KhmerSub Uninstall.bat"
$LFile = Join-Path $Upd "launcher.txt"
# install state: "installing" / "uninstalling" is written before the game archives change and replaced when it
# finished; if a run finds it still there, the last run was stopped half-way (window closed, PC off): this run repairs it.
$State = Join-Path $Upd "state.txt"; $script:Interrupted = $null
if ($Mode -ne "detect" -and (Test-Path $State)) {
    $st0 = (Get-Content $State -TotalCount 1).Trim()
    if ($st0 -match '^(installing|uninstalling)') { $script:Interrupted = $st0; Say "The last run did not finish ($st0). This run repairs it." Yellow }
}

# ---------- 1b. which launcher: -Launcher, else the saved choice, else what is next to the mods folder, else ask ----------
$kind = $Launcher; $how = "given on the command line"
if (-not $kind -and (Test-Path $LFile)) {
    $s = (Get-Content $LFile -TotalCount 1).Trim().ToLower()
    if ($LNames.ContainsKey($s)) { $kind = $s; $how = "saved from the last install" }
}
# Vodka and Vodka Continued work the same way (same layer and loader): when the player picked Vodka Continued, say so
if ($script:ForceKind -eq "vc" -and $kind -eq "vodka" -and -not $Launcher) { $kind = "vc"; $how = "found in the folder you chose" }
# Amer and Suspect work like Larp More Better (same layer and loader); test installs saved "lmb": name the real launcher
if ($kind -eq "lmb" -and -not $Launcher) {
    $fk = if ($script:ForceKind) { $script:ForceKind } else { Find-Launcher $mods }
    if ($fk -eq "amer" -or $fk -eq "suspect") { $kind = $fk; $how = "found in the folder you chose" }
}
if (-not $kind -and $script:ForceKind) { $kind = $script:ForceKind; $how = "found in the folder you chose" }
if (-not $kind) {
    $found = Find-Launcher $mods
    $top = Split-Path $mods -Parent
    if ($LNames.ContainsKey($found)) {
        $kind = $found; $how = "found in $top"
        $q = if ($Mode -eq "uninstall") { T "ask_uninstall" "Found $($LNames[$kind]). Remove the Khmer from $($LNames[$kind])?" $LNames[$kind] } else { T "ask_install" "Found $($LNames[$kind]). Install the Khmer for $($LNames[$kind])?" $LNames[$kind] }
        if ($picked -and -not (Ask "$q`n`n$top")) { Fail "Cancelled. Nothing was changed." "cancelled" }
    } else {
        $what = if ($found -eq "both") { "MORE THAN ONE launcher (Vodka Launcher / Vodka Continued / Larp More Better / Amer / Suspect)" } else { "no launcher .exe (vodka.exe, vodka-continued.exe, larp-launcher.exe or AmerLauncher.exe)" }
        Say "Launcher check: found $what next to the mods folder ($top)." Yellow
        if ($NoPopup) { Fail "Could not tell which launcher this mods folder belongs to (found $what in $top). Run Install Khmer.bat and choose the launcher folder. Nothing was changed." }
        $kind = if (Ask "Found $what in:`n$top`n`nIs this mods folder for Larp More Better, Amer or Suspect?`n`nYes = Larp More Better, Amer or Suspect`nNo = Vodka Launcher or Vodka Continued") { "lmb" } else { "vodka" }
        $how = "chosen by you"
    }
}
$LName = $LNames[$kind]; $Layer = Layer-Of $kind; $IsLarp = $LarpKinds -contains $kind
Say "Launcher    : $LName ($how)"
if ($Mode -eq "detect") { Say "Detect only: nothing was changed." Green; exit 0 }

# ---------- 2. the game and the launcher must be closed ----------
if ($Mode -ne "buildonly" -and (Get-Process | Where-Object { $_.ProcessName -match $Running })) {
    Fail "Please close the game AND $LName first (also Vodka Launcher / Vodka Continued / Larp More Better / Amer / Suspect if one is open), then run this again. Nothing was changed." "close_first"
}
if ($script:Interrupted -and $Mode -ne "buildonly") {
    Popup (T "interrupted" "The last install or uninstall was stopped before it finished. This run will repair it. Your saves and your game folder were not touched.") "Warning"
}

# ---------- uninstall ----------
if ($Mode -eq "uninstall") {
    # started from "KhmerSub Uninstall.bat": this script lives inside the folder it is about to remove: log to TEMP instead
    if ($Root.StartsWith($Upd, [StringComparison]::OrdinalIgnoreCase)) { $Log = Join-Path $env:TEMP "KhmerSub_uninstall_log.txt"; Set-Content $Log "" -Encoding utf8 }
    Say "Removing the Khmer translation (about 1-2 minutes) ..." Cyan
    $list = Vice @("--layer", $Layer, "mod", "list", "--mods", $mods)
    if ($list -notmatch "KhmerNative") {
        # repair after a stopped run: the mod is no longer listed, but the archives it went into may still be in
        # mods\rpf. When KhmerNative was the only vicerpf mod, remove those 3 and the empty folders. When another
        # vicerpf mod is listed, change nothing and stop (that case is not tested).
        if ($script:Interrupted) {
            $script:Stage = "commit"
            $rpfDir = Join-Path $mods "rpf"
            if ((Test-Path $rpfDir) -and $list -notmatch "no mods installed") {
                # another vicerpf mod shares these archives: not tested, so touch nothing and say what to do
                Fail "The last uninstall was stopped, and another mod is installed in this mods folder. KhmerSub did not change anything, to keep your other mod safe. Please ask us on Telegram: $Telegram"
            }
            if (Test-Path $rpfDir) {
                $ours = @(Get-ChildItem $rpfDir -Recurse -File -Include "data.rpf", "story000.rpf", "shared_minigame000.rpf" -ErrorAction SilentlyContinue)
                foreach ($f0 in $ours) { Remove-Item $f0.FullName -Force; Say "Repair: removed the leftover rebuilt archive $($f0.FullName.Substring($mods.Length + 1))" }
                # empty folders left behind (only empty ones are removed, deepest first)
                Get-ChildItem $rpfDir -Recurse -Directory -ErrorAction SilentlyContinue | Sort-Object { $_.FullName.Length } -Descending |
                    Where-Object { -not (Get-ChildItem $_.FullName -Force) } | ForEach-Object { Remove-Item $_.FullName -Force }
                if (-not (Get-ChildItem $rpfDir -Force)) { Remove-Item $rpfDir -Force }
            }
            $script:Stage = "done"
            Say "Repair: the stopped run is cleaned up." Green
        }
        $left = @($Upd, $UpdBat, $UnBat | Where-Object { Test-Path $_ })
        if ($left.Count) { Remove-Item $left -Recurse -Force -ErrorAction SilentlyContinue; Say "Removed KhmerSub's leftover files: $($left -join ', ')" }
        if ($script:Interrupted) { Say "Removed. The game is back to normal." Green; Popup (T "removed" "Removed. The game is back to normal (Italian included)."); exit 0 }
        Popup (T "not_installed" "The Khmer translation is not installed here. Nothing was changed."); Say "The Khmer translation is not installed. Nothing else was changed."; exit 0
    }
    New-Item -ItemType Directory -Force $Upd | Out-Null; Set-Content $State "uninstalling $Version $(Get-Date -Format s)" -Encoding ascii
    $Steps = [ordered]@{ install = 120 }; $TotalW = 120
    $script:Stage = "commit"
    Start-Step "install" "Removing the Khmer and rebuilding the game archives"
    Vice @("--layer", $Layer, "mod", "uninstall", $game, "KhmerNative", "--mods", $mods) "Removing the Khmer and rebuilding the game archives" 120 | Out-Null
    $list = Vice @("--layer", $Layer, "mod", "list", "--mods", $mods)
    if ($list -match "KhmerNative") { Fail "Removing the Khmer did not finish. Run 'KhmerSub Uninstall.bat' again. Your saves and your game folder were not touched. (Details: install_log.txt)" "failed_uninstall" }
    $script:Stage = "done"
    Remove-Item $Upd -Recurse -Force -ErrorAction SilentlyContinue; Remove-Item $UpdBat, $UnBat -Force -ErrorAction SilentlyContinue
    Write-Progress -Activity $Title -Completed; Write-Host ""
    Say "Removed. The game is back to normal. (The mod loader vicerpf_mods.dll stays, other mods may use it.)" Green
    Popup (T "removed" "Removed. The game is back to normal (Italian included).")
    exit 0
}

# ---------- 3. space ----------
$free = [math]::Round((Get-PSDrive ($mods.Substring(0, 1))).Free / 1GB, 1)
$have = 0; $r = Join-Path $mods "rpf"
if (Test-Path $r) { $have = [math]::Round(((Get-ChildItem $r -Recurse -File | Measure-Object Length -Sum).Sum) / 1GB, 1) }
$need = 25   # also for a re-install / update: the new archives (about 20 GB) are written before the old ones are deleted
$why = if ($have -ge 1) { " - for a short time: the new game archives are written before the old $have GB are deleted" } else { " - about 20 GB of it is the rebuilt game archives, uninstall gives it back" }
Say "Free space on drive $($mods.Substring(0,1)): $free GB (needs about $need GB$why)"
if ($Mode -ne "buildonly" -and $free -lt $need) {
    $m = "Not enough disk space: about $need GB free is needed on drive $($mods.Substring(0,1)): (you have $free GB). Nothing was changed."
    Write-Host ""; Say "ERROR: $m" Red; Popup (T "no_space" $m $need $mods.Substring(0, 1)) "Error"; exit 1
}
# the temporary work folder (%TEMP%, usually drive C:) holds the game text and the built mod for a few minutes
$tdrv = $env:TEMP.Substring(0, 1); $tneed = 2
if ($tdrv -ine $mods.Substring(0, 1)) {
    $tfree = [math]::Round((Get-PSDrive $tdrv).Free / 1GB, 1); Say "Free space on drive ${tdrv}: (temporary files): $tfree GB (needs about $tneed GB)"
    if ($tfree -lt $tneed) {
        $m = "Not enough disk space for the temporary files: about $tneed GB free is needed on drive ${tdrv}: (you have $tfree GB). Nothing was changed."
        Write-Host ""; Say "ERROR: $m" Red; Popup (T "no_space" $m $tneed $tdrv) "Error"; exit 1
    }
}

# ---------- 3b. the mod loader: decided now, before anything changes; copied after the install ----------
$loader = Join-Path $mods "vicerpf_mods.dll"; $loaderDo = "keep"
$loaderSrc = if ($IsLarp) { Join-Path $Files "vicerpf_lmb\vicerpf_mods.dll" } else { Join-Path $Files "vicerpf\vicerpf_mods.dll" }
if (-not (Test-Path $loader)) { $loaderDo = "add" }
elseif ($IsLarp) {
    $lh = (Get-FileHash $loader -Algorithm SHA256).Hash.ToUpper()
    if ($lh -eq $LoaderLmb) { $loaderDo = "keep"; Say "Mod loader: the fixed loader for $LName is already there." }
    elseif ($LoaderOfficial -contains $lh) { $loaderDo = "replace"; Say "Mod loader: the official loader is there; $LName needs the fixed one, it will be replaced (a backup is kept)." }
    else {
        Say "Mod loader: an unknown vicerpf_mods.dll is in the mods folder ($($lh.Substring(0,16))...)." Yellow
        if ($NoPopup) { Fail "An unknown mod loader (vicerpf_mods.dll) is in $mods. $LName needs the fixed loader for the Khmer to show. Run Install Khmer.bat to choose. Nothing was changed." }
        if (-not (Ask ((T "ask_loader" "A different vicerpf_mods.dll is in the mods folder. $LName needs the one that comes with KhmerSub, or the game stays in English. Replace it? A copy of the old file is kept." $LName) + "`n`n$mods"))) { Fail "Cancelled. Nothing was changed." "cancelled" }
        $loaderDo = "replace"
    }
}
Say "This usually takes 4-7 minutes. The bar below shows how far it is and the time left. Do not close this window." Yellow
if ($Mode -eq "install") {   # the install starts only when OK is pressed; X / Esc here = cancelled, nothing changed yet
    if (-not (Ready (T "working" "Ready to install. Press OK to start. This takes about 4 to 7 minutes. Do not close the black window. You can watch the progress bar there."))) { Fail "Cancelled. Nothing was changed." "cancelled" }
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
Start-Step "read" "Reading your game's text"
$i = 0
foreach ($p in $parts) {
    $i++; $what = "Reading your game's text ($i of $($parts.Count))"
    Show-Progress (($i - 1) / $parts.Count) $what
    try { Vice @("convert", "$game\$($p[1])", "-o", (Join-Path $Work $p[0])) | Out-Null }
    catch { Fail "Could not read the game text. This translation is only for game build 1.0.2.1 (see install_log.txt). Nothing was changed." "wrong_build" }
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
    if ($msg -match "GAME_VERSION") { Fail "Your game is not build 1.0.2.1, which this translation was made for. Nothing was changed." "wrong_build" }
    Fail "Building the mod failed before anything was changed. Nothing was changed. Details are in install_log.txt." "failed_safe"
} finally { $ps.Dispose() }
if ($Mode -eq "buildonly") { Write-Progress -Activity $Title -Completed; Say "Build only: mod written to $mod" Green; exit 0 }
Start-Step "check" "Checking the mod against your game"
Vice @("mod", "check", $game, $mod) "Checking the mod against your game" $Steps["check"] | Out-Null

# ---------- 6. install ----------
# commit point: from here on the launcher's game archives change. "installing" stays in state.txt until it is verified.
New-Item -ItemType Directory -Force $Upd | Out-Null
Set-Content $State "installing $Version $(Get-Date -Format s)" -Encoding ascii
$script:Stage = "commit"
Start-Step "install" "Installing into the game (the big story archive takes the longest)"
Vice @("--layer", $Layer, "mod", "install", $game, $mod, "--mods", $mods) "Installing into the game (the big story archive takes the longest)" $Steps["install"] | Out-Null
# ---------- 6b. verify before saying "Installed!": the mod is listed and the 3 rebuilt archives are there ----------
$list = Vice @("--layer", $Layer, "mod", "list", "--mods", $mods)
$miss = @("data.rpf", "story000.rpf", "shared_minigame000.rpf" | Where-Object { -not (Get-ChildItem (Join-Path $mods "rpf") -Recurse -Filter $_ -File -ErrorAction SilentlyContinue | Where-Object Length -gt 0) })
if ($list -notmatch "KhmerNative" -or $miss.Count) {
    Fail "The install did not finish correctly (mod listed: $($list -match 'KhmerNative'); missing archives: $($miss -join ', ')). Run Install Khmer.bat again to repair it. Your saves and your game folder were not touched." "failed_commit"
}
Say "Verified: KhmerNative is installed and the 3 rebuilt game archives are in place." Green
Remove-Item $Work -Recurse -Force -ErrorAction SilentlyContinue
Write-Host ""
if ($loaderDo -eq "add") { Copy-Item $loaderSrc $loader; Say "Added the mod loader (vicerpf_mods.dll) for $LName to the mods folder." }
if ($loaderDo -eq "replace") {
    $bak = "$loader.before-khmersub"
    if (Test-Path $bak) { $bak = "$loader.before-khmersub-" + (Get-Date -Format "yyyyMMdd-HHmmss") }
    Copy-Item $loader $bak; Copy-Item $loaderSrc $loader -Force
    Say "Replaced the mod loader with the fixed one for $LName (old one kept as $(Split-Path $bak -Leaf))."
}

# ---------- 7. the update button: "KhmerSub Update.bat" in the mods folder ----------
try {
    New-Item -ItemType Directory -Force $Upd | Out-Null
    Copy-Item (Join-Path $Files "update.ps1") (Join-Path $Upd "update.ps1") -Force
    Set-Content (Join-Path $Upd "version.txt") $Version -Encoding ascii
    Set-Content (Join-Path $Upd "game_path.txt") $game -Encoding utf8
    Set-Content $LFile $kind -Encoding ascii
    if ($IsLarp) {   # the fixed loader is MIT licensed: its license and notices go with it
        $ld = Join-Path $Upd "loader_lmb"; New-Item -ItemType Directory -Force $ld | Out-Null
        Copy-Item (Join-Path $Files "vicerpf_lmb\LICENSE"), (Join-Path $Files "vicerpf_lmb\THIRD_PARTY_NOTICES.md"), (Join-Path $Files "vicerpf_lmb\README_LOADER.md") $ld -Force
    }
    # The update runs FROM this .bat, so it is only rewritten when its text really changes, and everything after
    # "@echo off" is ONE line: cmd has read the whole line before the update starts, so a rewrite can't break it.
    $batText = "@echo off`r`ntitle GTAVI KhmerSub by MonyX - Check for updates & powershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0KhmerSub-by-MonyX\update.ps1`" & echo. & pause & exit /b`r`n"
    $batNow = if (Test-Path $UpdBat) { [IO.File]::ReadAllText($UpdBat) } else { $null }
    if ($batNow -ne $batText) { [IO.File]::WriteAllText($UpdBat, $batText, [Text.Encoding]::ASCII) }
    Say "Added 'KhmerSub Update.bat' to the mods folder: double-click it any time to check for a new version."
} catch { Say "Could not add the update button: $_" Yellow }
# ---------- 7b. the uninstall button: "KhmerSub Uninstall.bat" works even after the downloaded ZIP is deleted ----------
try {
    $tool = Join-Path $Upd "tool\files"; New-Item -ItemType Directory -Force (Join-Path $tool "vicerpf") | Out-Null
    Copy-Item (Join-Path $Files "installer.ps1") $tool -Force
    if (Test-Path (Join-Path $Files "ui_text.json")) { Copy-Item (Join-Path $Files "ui_text.json") $tool -Force }
    Copy-Item (Join-Path $Files "vicerpf\vicerpf.exe"), (Join-Path $Files "vicerpf\LICENSE"), (Join-Path $Files "vicerpf\THIRD_PARTY_NOTICES.md") (Join-Path $tool "vicerpf") -Force
    # one line after "@echo off": the uninstall deletes this .bat, and cmd has already read the whole line
    $unText = "@echo off`r`ntitle GTAVI KhmerSub by MonyX - Uninstall & powershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0KhmerSub-by-MonyX\tool\files\installer.ps1`" -Mode uninstall -ModsPath `"%~dp0.`" & echo. & pause & exit /b`r`n"
    [IO.File]::WriteAllText($UnBat, $unText, [Text.Encoding]::ASCII)
    Say "Added 'KhmerSub Uninstall.bat' to the mods folder: double-click it to remove the Khmer, even without the ZIP."
} catch { Say "Could not add the uninstall button: $_ (Uninstall Khmer.bat in the ZIP still works.)" Yellow }
Set-Content $State "installed $Version $(Get-Date -Format s)" -Encoding ascii
$script:Stage = "done"

Write-Progress -Activity $Title -Completed
Write-Host ("`r  [100%]  Done!".PadRight(110)) -ForegroundColor Green
$min = [math]::Round(((Get-Date) - $t0).TotalMinutes, 1)
$lmbNote = if ($kind -eq "lmb") { "`n`nLarp More Better: turn Clean Launch OFF, or the Khmer is not loaded." }
           elseif ($kind -eq "amer") { "`n`nAmer: start the game with PLAY + MODS (plain PLAY starts it without mods)." }
           elseif ($kind -eq "suspect") { "`n`nSuspect: use the Classic engine. Do not press 'Play once without mods'." } else { "" }
Say "DONE in $min minutes. Start the game with $LName and choose KHMER in the language settings." Green
if ($lmbNote) { Say ($lmbNote.Trim()) Yellow }
Say "Found a wrong or strange translation? Tell us on Telegram: $Telegram" Yellow
# one note per launcher (none for Vodka / Vodka Continued)
$okParts = New-Object System.Collections.ArrayList
[void]$okParts.Add(@("installed", "Installed! Start the game with $LName and choose KHMER in the language settings. Khmer takes the place of Italian. English and the other languages are unchanged.", $LName))
if ($kind -eq "lmb")     { [void]$okParts.Add(@("note_larp", "Larp More Better: turn Clean Launch OFF, or the Khmer is not loaded.")) }
if ($kind -eq "amer")    { [void]$okParts.Add(@("note_amer", "Amer: start the game with PLAY + MODS (plain PLAY starts it without mods).")) }
if ($kind -eq "suspect") { [void]$okParts.Add(@("note_suspect", "Suspect: use the Classic engine. Do not press 'Play once without mods'.")) }
[void]$okParts.Add(@("how_update", "To check for updates later, double-click 'KhmerSub Update.bat' in your mods folder."))
[void]$okParts.Add(@("how_remove_if_in_mods", "To remove the Khmer later, double-click 'KhmerSub Uninstall.bat' in your mods folder."))
[void]$okParts.Add(@("telegram", "Press OK to open our Telegram group: report wrong translations and get news about updates."))
$okText = T-Many $okParts
Popup $okText
if (-not $NoPopup) { try { Start-Process $Telegram } catch { Say "Open this link to join us: $Telegram" Yellow } }
