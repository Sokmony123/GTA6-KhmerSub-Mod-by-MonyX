-- KhmerSubs 0.2: shows Khmer over the game's English subtitles.
-- Works by itself. PAGE UP turns it off/on. END turns the missing line catcher off/on.
-- Lines with no Khmer yet stay English.
-- Reads the game's subtitle list (read only) and draws the Khmer in Kantumruy Pro.

local SUB_DATA_OFF = 0xAB83DC8   -- "pattern subtitle_data" in ViceHook.log, game build 1.0.2.1
local LIST_OFF, STRIDE, SLOTS = 0x30, 0x18, 5

-- Kantumruy Pro (Google Fonts, SIL Open Font License, see KantumruyPro-OFL.txt), SemiBold.
local font = vh.font("KantumruyPro.ttf", 600) or vh.font("Khmer UI") or vh.font("DaunPenh")

local function norm(s)
  s = s:gsub("~[^~]*~", " "):gsub("%s+", " ")
  return (s:gsub("^ ", ""):gsub(" $", ""))
end

-- load khmer_1.tsv, khmer_2.tsv, ...: english <TAB> khmer, one pair a line
-- (vh.read_file reads at most 4 MB, so the list is split into parts)
-- Loading is spread over many frames (500 lines a frame, about 3 s in all) so the game never hitches.
local khmer, count, files = {}, 0, 0
local loader = coroutine.create(function()
  for part = 1, 50 do
    local data = vh.read_file(("khmer_%d.tsv"):format(part))
    if not data then break end
    files = part
    coroutine.yield()
    local done = 0
    for line in data:gmatch("[^\r\n]+") do
      local e, k = line:match("^(.-)\t(.+)$")
      if e then
        khmer[norm(e)] = k; count = count + 1
        -- timed lines (~sl:...~) are shown one piece at a time: also map each piece
        if e:find("~sl:", 1, true) then
          local ep, kp = {}, {}
          for p in (e .. "~sl:~"):gmatch("(.-)~sl:[^~]*~") do ep[#ep + 1] = p end
          for p in (k .. "~sl:~"):gmatch("(.-)~sl:[^~]*~") do kp[#kp + 1] = p end
          if #ep == #kp then
            for i = 1, #ep do
              local key = norm(ep[i])
              if key ~= "" and kp[i]:find("%S") and not khmer[key] then khmer[key] = kp[i] end
            end
          end
        end
      end
      done = done + 1
      if done % 500 == 0 then coroutine.yield() end
    end
    data = nil
  end
  vh.log(("KhmerSubs: %d Khmer lines loaded from %d files, font %s"):format(count, files, tostring(font)))
  vh.notify(("KhmerSubs ready: %d Khmer lines"):format(count))
end)

local function display(k)
  -- ~n~ is a new line; other ~codes~ are dropped for the overlay
  k = k:gsub("~n~", "\n"):gsub("~[^~]*~", ""):gsub("[ \t]+\n", "\n"):gsub("\n[ \t]+", "\n")
  return (k:gsub("^%s+", ""):gsub("%s+$", ""))
end

local style = vh.text_style and vh.text_style({
  size = 0.032, font = font or 0, color = 0xFFFFFFFF,
  outline = 0.0022, outline_color = 0x000000FF,
  align = 1, fit = "wrap", line_spacing = 1.15,
})

-- "clean" style: like the game's own subtitles (white, dark outline and shadow, no box).
-- Use it with the game's subtitles turned OFF: the mod then draws every line itself,
-- Khmer when there is a translation and English when there is not.
local cleanStyle = vh.text_style and vh.text_style({
  size = 0.035, font = font or 0, color = 0xFFFFFFFF,
  outline = 0.0016, outline_color = 0x000000E6,
  shadow_x = 0.0, shadow_y = 0.002, shadow_blur = 0.004, shadow_color = 0x000000B0,
  align = 1, fit = "wrap", line_spacing = 1.12,
})

-- mode is kept in settings.txt: "box" (game subtitles on, Khmer box covers them) or "clean"
-- catch=off in settings.txt turns the missing line catcher off (END toggles it in game)
local settingsText = vh.read_file("settings.txt") or ""
local mode = settingsText:match("mode=(%a+)") or "box"
if mode ~= "clean" then mode = "box" end
local catchOn = settingsText:match("catch=(%a+)") ~= "off"
local function saveSettings()
  vh.write_file("settings.txt", "mode=" .. mode .. "\ncatch=" .. (catchOn and "on" or "off") .. "\n")
end
local layoutDirty = false

local enabled = true
vh.hotkey("PAGEUP", function()
  enabled = not enabled
  vh.notify("KhmerSubs " .. (enabled and "ON" or "OFF"))
end)
-- the soft backdrop picture: 128 x 32, black, opaque inside, smooth fade at the outer edges
local glow
do
  local GW, GH = 128, 32
  local fx, fy = 0.10, 0.30          -- the part of each side that fades
  local function ramp(t, f)          -- 0 at the edge -> 1 once f inside, smooth
    if t >= f then return 1 end
    local u = t / f
    return u * u * (3 - 2 * u)
  end
  local px = {}
  for yy = 0, GH - 1 do
    local ty = math.min(yy + 0.5, GH - yy - 0.5) / GH
    for xx = 0, GW - 1 do
      local tx = math.min(xx + 0.5, GW - xx - 0.5) / GW
      local a = math.floor(255 * ramp(tx, fx) * ramp(ty, fy) + 0.5)
      -- premultiplied dark grey-blue 0x16181D
      local r, g, b = 0x16 * a // 255, 0x18 * a // 255, 0x1D * a // 255
      px[#px + 1] = string.pack("<I4", (a << 24) | (r << 16) | (g << 8) | b)
    end
  end
  if vh.pixels then glow = vh.pixels(table.concat(px), GW, GH) end
end

local lastSwitch = 0
vh.hotkey("PAGEDOWN", function()
  -- one press can arrive twice: ignore a second one within 1.5 s
  local t = vh.ticks()
  if t - lastSwitch < 1500 then return end
  lastSwitch = t
  mode = (mode == "box") and "clean" or "box"
  saveSettings()
  layoutDirty = true
  vh.notify(mode == "clean"
    and "KhmerSubs: clean style (turn the game's subtitles OFF)"
    or "KhmerSubs: box style (turn the game's subtitles ON)")
end)

-- END: missing line catcher off / on (remembered in settings.txt). Khmer subtitles stay on.
local lastCatchSwitch = 0
vh.hotkey("END", function()
  local t = vh.ticks()
  if t - lastCatchSwitch < 1500 then return end   -- one press can arrive twice
  lastCatchSwitch = t
  catchOn = not catchOn
  saveSettings()
  vh.notify("KhmerSubs: missing line catcher " .. (catchOn and "ON" or "OFF"))
end)

-- cache: English text on screen -> Khmer to draw (false = no translation yet)
local cache, cacheSize = {}, 0
local function lookup(ptr)
  local s = vh.mem_string(ptr)
  if not s then return false end
  local v = cache[s]
  if v ~= nil then return v, s end
  local k = khmer[norm(s)]
  v = k and display(k) or false
  if cacheSize > 400 then cache, cacheSize = {}, 0 end
  cache[s] = v; cacheSize = cacheSize + 1
  return v, s
end

local function countLines(s, sep)
  local n = 1
  for _ in s:gmatch(sep) do n = n + 1 end
  return n
end

local base = vh.game_base()
local shown = {}

-- MISSING LINE CATCHER: every subtitle that has no Khmer yet is remembered (once) and
-- saved at most every 30 s, only when something new was caught. Each save writes ONLY the
-- new lines into a small new file (caught_0001.txt, caught_0002.txt, ...), so a save stays
-- tiny however long you play. caught.txt (the old single file) is still read at load.
-- tm\import_caught.ps1 reads caught.txt + every caught_*.txt. Nothing runs on frames with no new line.
local CATCH_EVERY, CATCH_MAX = 30000, 20000
local caught, caughtCount, caughtPending, caughtNew, caughtAt, caughtNext = {}, 0, {}, false, 0, 1
local function catchName(n) return string.format("caught_%04d.txt", n) end
do
  local function take(text)
    for l in text:gmatch("[^\r\n]+") do
      if not caught[l] then caught[l] = true; caughtCount = caughtCount + 1 end
    end
  end
  local old = vh.read_file("caught.txt")
  if old then take(old) end
  -- read caught_0001.txt upward; stop after 50 numbers in a row are missing, so a deleted
  -- file in the middle never makes a later save overwrite a file that is still there
  local n, misses = 1, 0
  while misses < 50 do
    local t = vh.read_file(catchName(n))
    if t then take(t); misses = 0; caughtNext = n + 1 else misses = misses + 1 end
    n = n + 1
  end
end
local function catchLine(s)
  if not catchOn then return end
  local one = s:gsub("[\r\n]", " ")
  if caught[one] or caughtCount >= CATCH_MAX or not one:find("%a") then return end
  caught[one] = true; caughtCount = caughtCount + 1
  caughtPending[#caughtPending + 1] = one; caughtNew = true
end
local function saveCaught(now)
  if not caughtNew or now - caughtAt < CATCH_EVERY then return end
  caughtNew, caughtAt = false, now
  vh.write_file(catchName(caughtNext), table.concat(caughtPending, "\n") .. "\n")
  caughtNext, caughtPending = caughtNext + 1, {}
end
local lastKey, lastAt, layout, holdUntil = nil, 0, nil, nil
local buildLayout   -- defined below
local drawObjective -- defined below

vh.on_frame(function()
  if loader then
    local ok, err = coroutine.resume(loader)
    if not ok then vh.log("KhmerSubs load error: " .. tostring(err)) end
    if not ok or coroutine.status(loader) == "dead" then loader = nil end
    return
  end
  if not enabled or count == 0 then return end
  drawObjective(vh.ticks())
  local head = vh.mem_read(base + SUB_DATA_OFF, 8)
  if not head then return end
  local obj = string.unpack("<i8", head)
  if obj < 0x10000 then return end
  local list = vh.mem_read(obj + LIST_OFF, STRIDE * SLOTS)
  if not list then return end
  -- only the 5 text pointers decide what is on screen (the timers change every frame):
  -- the layout is worked out again only when they change, or twice a second to be safe
  local key = ""
  for i = 0, SLOTS - 1 do key = key .. list:sub(i * STRIDE + 1, i * STRIDE + 8) end
  local now = vh.ticks()
  if key ~= lastKey or now - lastAt > 500 or layoutDirty then
    lastKey, lastAt, layoutDirty = key, now, false
    local fresh = buildLayout(list)
    if fresh then
      layout = fresh
    elseif layout and not holdUntil then
      -- the line just ended, but the game fades its English out for a moment:
      -- keep the Khmer up a little longer to cover that fade
      holdUntil = now + HOLD_MS
    end
    if fresh then holdUntil = nil end
  end
  if holdUntil and now >= holdUntil then layout, holdUntil = nil, nil end
  if caughtNew then saveCaught(now) end
  if not layout then return end
  if mode == "clean" and cleanStyle then
    vh.draw.text_styled(layout.text, 0.06, layout.cleanY, 0.88, 0, cleanStyle)
    return
  end
  -- the panel: solid dark grey just bigger than the letters (it hides the English),
  -- then a soft fade drawn outside it in thin rings, each one lighter
  local x, t, w, h = layout.x, layout.top, layout.w, layout.h
  if glow then
    -- one smooth picture: solid inside, soft fade at its own edges
    vh.draw.image(glow, x - FADE_X, t - FADE_Y, w + 2 * FADE_X, h + 2 * FADE_Y, PANEL_OPACITY)
  else
    vh.draw.rect(x, t, w, h, PANEL_RGB | math.floor(255 * PANEL_OPACITY))
  end
  if style then
    -- the text gets the full width and is centred, so a short guess never wraps it
    vh.draw.text_styled(layout.text, 0.06, layout.y, 0.88, 0, style)
  else
    local ly = layout.y + 0.008
    for l in layout.text:gmatch("[^\n]+") do
      vh.draw.text(l, 0.5, ly, 0.036, 0xFFFFFFFF, 1, font or 0)
      ly = ly + 0.045
    end
  end
end)

-- Kantumruy Pro SemiBold is wider than the default font ViceHook can measure,
-- so a measured Khmer width is scaled up by KM_WIDE (with room to spare).
local KM_SIZE, KM_WIDE, MAX_W = 0.032, 1.05, 0.88
-- the measured English width is scaled by this to be sure the box covers it: 1.03 was too
-- tight ("I fuckin' know, bro, I was doing opposites!" peeked out on both sides), so 1.12
local ENG_W_PAD = 1.12

-- OBJECTIVE LINE ("Go to the boat", "Get in the car"): a separate HUD element, not a subtitle.
-- vh.hud.objective_text() says what it holds; it is asked 4 times a second (never every frame).
-- When it has Khmer, a small box like the subtitle one is drawn over it.
-- OBJ_MID = the middle of the game's objective line, from the top (0 = top, 1 = bottom of the screen).
-- Set from screenshots. Each new objective is logged once ("KhmerSubs objective:").
-- While a subtitle box is up the objective box waits (the game hides its objective during dialogue).
-- measured from a screenshot: the objective line sits lower than the subtitle row (0.896)
-- OBJ_ENG_SIZE: the game's objective letters are smaller than its subtitles, so measuring them at the
-- subtitle size (0.034) made the box much wider than the text; OBJ_OPACITY: lighter than the subtitle box
local OBJ_MID, OBJ_ENG_SIZE, OBJ_POLL = 0.960, 0.027, 250
local OBJ_OPACITY, OBJ_PAD = 0.82, 0.035
-- its own look: about the size of the game's objective letters (smaller than the subtitle
-- Khmer, 0.032; 0.036 looked far too big). Colours like the game's own objective: white, and the
-- part between ~o~ ... ~s~ (the place or person to go to) in the game's pink.
local OBJ_KM_SIZE, OBJ_COLOR = 0.026, 0xFFFFFFFF
local OBJ_HL = { o = 0xFF5FA2FF, b = 0x5DB4FFFF, y = 0xFFD45AFF, g = 0x6CD46CFF, r = 0xFF5A5AFF, p = 0xC08BFFFF }
local objStyleCache = {}
local function objStyleFor(color)
  local s = objStyleCache[color]
  if s == nil then
    s = vh.text_style and vh.text_style({ size = OBJ_KM_SIZE, font = font or 0, color = color,
      outline = 0.0018, outline_color = 0x000000FF, align = 0 }) or false
    objStyleCache[color] = s
  end
  return s
end
-- split "ទៅ~o~កន្លែងមុជទឹក~s~" into coloured pieces, each placed right after the one before it.
-- ViceHook can only measure its default font, so each piece is measured there and scaled by KM_WIDE.
-- nil for a line with ~n~ (drawn as one white line instead).
local function objPieces(k)
  if k:find("~n~", 1, true) then return nil end
  local pieces, color, pos = {}, OBJ_COLOR, 1
  while true do
    local a, b, code = k:find("~(%w*)~", pos)
    local piece = a and k:sub(pos, a - 1) or k:sub(pos)
    if piece ~= "" then pieces[#pieces + 1] = { text = piece, color = color } end
    if not a then break end
    if code == "s" then color = OBJ_COLOR elseif OBJ_HL[code] then color = OBJ_HL[code] end
    pos = b + 1
  end
  -- trim the spaces at both ends of the whole line
  if #pieces > 0 then
    pieces[1].text = pieces[1].text:gsub("^%s+", "")
    pieces[#pieces].text = pieces[#pieces].text:gsub("%s+$", "")
  end
  local total = 0
  for _, p in ipairs(pieces) do p.w = vh.text_width(p.text, OBJ_KM_SIZE) * KM_WIDE; total = total + p.w end
  local x = 0.5 - total / 2
  for _, p in ipairs(pieces) do p.x = x; x = x + p.w end
  return pieces, total
end
-- the game shows an objective for a few seconds, then hides it while objective_text() still holds it,
-- so the Khmer box shows for OBJ_SHOW_MS from the moment the objective changes
local OBJ_SHOW_MS = 8000
local objStyle = vh.text_style and vh.text_style({
  size = OBJ_KM_SIZE, font = font or 0, color = OBJ_COLOR,
  outline = 0.0018, outline_color = 0x000000FF,
  align = 1, fit = "wrap", line_spacing = 1.15,
})
local objAt, objEnglish, objLayout, objUntil = 0, nil, nil, 0
function drawObjective(now)
  if not (vh.hud and vh.hud.objective_text) then return end
  if now - objAt >= OBJ_POLL then
    objAt = now
    local ok, ot = pcall(vh.hud.objective_text)
    if not ok or type(ot) ~= "string" then ot = "" end
    if ot ~= objEnglish then
      objEnglish, objLayout = ot, nil
      if ot ~= "" then
        local k = khmer[norm(ot)]
        vh.log(("KhmerSubs objective: %q khmer=%s"):format(ot:sub(1, 120), k and "yes" or "no"))
        if k then
          local text = display(k)
          local pieces, kmW = objPieces(k)
          if not pieces then kmW = vh.text_width(text, OBJ_KM_SIZE) * KM_WIDE end
          local engW = vh.text_width(norm(ot), OBJ_ENG_SIZE)
          local w = math.max(0.08, math.min(MAX_W, math.max(kmW, engW * ENG_W_PAD) + OBJ_PAD))
          local h = 0.040
          objLayout = { text = text, pieces = pieces, x = 0.5 - w / 2, w = w, top = OBJ_MID - h / 2, h = h,
                        y = OBJ_MID - 0.016 - 0.003 }
          objUntil = now + OBJ_SHOW_MS
        else
          catchLine(ot)
        end
      end
    end
  end
  local L = objLayout
  if not L or layout or now > objUntil then return end
  if glow then
    vh.draw.image(glow, L.x - FADE_X, L.top - FADE_Y, L.w + 2 * FADE_X, L.h + 2 * FADE_Y, OBJ_OPACITY)
  else
    vh.draw.rect(L.x, L.top, L.w, L.h, PANEL_RGB | math.floor(255 * OBJ_OPACITY))
  end
  if L.pieces and objStyleFor(OBJ_COLOR) then
    for _, p in ipairs(L.pieces) do vh.draw.text_styled(p.text, p.x, L.y, 0, 0, objStyleFor(p.color)) end
  elseif objStyle then vh.draw.text_styled(L.text, 0.06, L.y, 0.88, 0, objStyle)
  else vh.draw.text(L.text, 0.5, L.y + 0.008, 0.036, 0xFFFFFFFF, 1, font or 0) end
end
PANEL_RGB = 0x16181D00          -- dark grey-blue (RRGGBB00), softer than pure black
PANEL_OPACITY = 0.95           -- 1 = solid; lower lets the scene (and the English) show through
FADE_X, FADE_Y = 0.03, 0.016
ENG_MID = 0.896                 -- the middle of the game's one-row English line (fraction of height)
ENG_ROW = 0.044                 -- the height of one row of the game's English
HOLD_MS = 450                  -- keep the Khmer this long after a line ends (the game's fade-out)
ENG_WRAP = 0.55               -- where the game wraps its English (fraction of screen width)

function buildLayout(list)
  local n, engLines, engW, kmW = 0, 0, 0, 0
  local kmRows = {}
  for i = 0, SLOTS - 1 do
    local ptr = string.unpack("<i8", list, i * STRIDE + 1)
    if ptr > 0x10000 then
      local k, s = lookup(ptr)
      if not k and s and s ~= "" then catchLine(s) end
      -- clean style draws untranslated lines too (in English), since the game's are off
      if not k and s and mode == "clean" then k = display(s) end
      if k and k ~= "" then
        n = n + 1; shown[n] = k
        for row in (k .. "\n"):gmatch("(.-)\n") do
          local w = vh.text_width(row, KM_SIZE) * KM_WIDE
          kmRows[#kmRows + 1] = w
          if w > kmW then kmW = w end
        end
        for part in (s .. "~n~"):gmatch("(.-)~n~") do
          -- the game wraps a long English line at about ENG_WRAP of the screen's width
          local w = vh.text_width(norm(part), 0.034)
          engLines = engLines + math.max(1, math.ceil(w / ENG_WRAP))
          -- a wrapped line's rows can be nearly as wide as the game's text area: cover that
          w = math.min(w, ENG_WRAP)
          if w > engW then engW = w end
        end
      end
    end
  end
  if n == 0 then return nil end
  local text = table.concat(shown, "\n", 1, n)
  -- the box fits the wider of the English line and the Khmer, up to MAX_W of the screen;
  -- a Khmer row longer than that wraps, and the box gets a row taller for it
  -- just the size of the Khmer text, with a little room around it
  local w = math.max(0.08, math.min(MAX_W, math.max(kmW, engW * ENG_W_PAD) + 0.05))
  local kmLines = 0
  for _, rw in ipairs(kmRows) do kmLines = kmLines + math.max(1, math.ceil(rw / 0.86 - 0.02)) end
  local lines = kmLines
  local textH = 0.040 * kmLines
  -- the panel spans every row of the game's English (its rows stack up from the bottom
  -- row, whose middle is ENG_MID) and is at least tall enough for the Khmer
  local eRows = math.max(engLines, 1)
  local engBottom = ENG_MID + ENG_ROW / 2 + 0.006
  local engTop = ENG_MID - ENG_ROW / 2 - ENG_ROW * (eRows - 1) - 0.006
  local h = math.max(0.040 * lines + 0.016, engBottom - engTop)
  local mid = (engTop + engBottom) / 2
  local top = math.min(0.955 - h, mid - h / 2)
  -- clean style: the bottom row sits where the game's own subtitles sit
  local wrapRows = 0
  for _, rw in ipairs(kmRows) do wrapRows = wrapRows + math.max(1, math.ceil(rw / 0.84 - 0.02)) end
  return { text = text, w = w, h = h, top = top, x = 0.5 - w / 2,
           y = top + (h - textH) / 2 - 0.004,
           cleanY = 0.905 - 0.044 * wrapRows }
end

vh.log("KhmerSubs: loading the Khmer lines (about 5 s)")
--
