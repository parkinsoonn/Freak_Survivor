-- Büyük boss "Gölge Rahip" (32x32): yukarıdan bakış, kapüşonlu koyu mor cüppe, sağ elinde küreli asa; yüz alta (oyuncuya) bakar.
-- Çalıştırma: aseprite -b --script-param out=<klasör> --script boss_rahip.lua

local OUT = app.params["out"]
dofile(OUT .. "/../ui/ui_common.lua")
-- Cüppe tonları yalnız bu boss'a özel: koyu mor, en koyu gölge, açık kenar
UI.P.v = "3a2252"
UI.P.V = "1f1230"
UI.P.m = "5e3a86"

local S = 32
local CX, CY = 15.5, 15.5

-- Elips içi: fn(x, y, dx, dy) renk ya da nil döner
local function ell(g, cx, cy, rx, ry, fn)
  for y = 0, S - 1 do
    for x = 0, S - 1 do
      local dx, dy = x + 0.5 - cx, y + 0.5 - cy
      if (dx / rx) ^ 2 + (dy / ry) ^ 2 <= 1 then
        local c = fn(x, y, dx, dy)
        if c then UI.set(g, x, y, c) end
      end
    end
  end
end

local function line(g, x0, y0, x1, y1, c)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
  for i = 0, math.ceil(n) do
    local t = n == 0 and 0 or math.min(i / n, 1)
    UI.set(g, math.floor(x0 + (x1 - x0) * t), math.floor(y0 + (y1 - y0) * t), c)
  end
end

-- Sabit sahte rastgele (çözülme sırası her çalıştırmada aynı)
local function hash(x, y)
  local v = math.sin(x * 12.9898 + y * 78.233) * 43758.5453
  return v - math.floor(v)
end

-- Gölge havuzu (belirme ve ölüm)
local function pool(g, rx, ry)
  ell(g, CX, CY + 3, rx, ry, function(x, y, dx, dy)
    local e = (dx / rx) ^ 2 + (dy / ry) ^ 2
    if e > 0.7 then return (x + y) % 3 == 0 and "P" or "m" end
    return e > 0.3 and "V" or "k"
  end)
end

-- o: sc ölçek, dy kayma, hem etek dalgası, arms kollar açık, orbY/orbR asa küresi, orb/core renkleri, eye göz rengi,
--    flare cüppe dikenleri, rays küre parlaması, runes rün halkası yarıçapı, rot rün açısı, aura renk, phase
local function priest(o)
  local g = UI.grid(S, S)
  local s = o.sc or 1
  local cx, cy = CX, CY + (o.dy or 0)
  local hem = o.hem or 0

  -- Öfke: cüppe kenarından dışa dikenler
  if (o.flare or 0) > 0 then
    for i = 0, 11 do
      local a = i * math.pi / 6 + 0.26
      local r0x, r0y = 9.5 * s, 10.5 * s
      local x0, y0 = cx + math.cos(a) * r0x, cy + 1.5 * s + math.sin(a) * r0y
      local l = o.flare + (i % 2)
      line(g, x0, y0, x0 + math.cos(a) * l, y0 + math.sin(a) * l, "V")
    end
  end

  -- Cüppe: sol üst açık kenar, sağ alt gölge, etek dalgalı
  ell(g, cx, cy + 1.5 * s, 10 * s, 11 * s, function(x, y, dx, dy)
    if dy > 9 * s and (math.floor(x / 3) + hem) % 2 == 0 then return nil end
    if dx > 3 * s and dy > 2 * s then return "V" end
    if dx < -5 * s and dy < 1 * s then return "m" end
    return "v"
  end)
  -- Cüppe kıvrımları
  if s >= 0.75 then
    for _, fx in ipairs({ -4, 4 }) do
      line(g, cx + fx * s, cy + 5 * s, cx + fx * 1.3 * s, cy + 10 * s, "V")
    end
  end

  -- Kollar: normalde yanda, arms'ta iki yana açık; asa sağ elde
  local ax, ay = (o.arms and 12.5 or 9) * s, (o.arms and 1 or 4.5) * s
  local hx, hy = cx + ax, cy + ay + 2.5 * s
  local orbX, orbY = hx + 0.5, cy + (-9 + (o.orbY or 0)) * s
  line(g, hx, hy + 3 * s, orbX, orbY, "N")
  for _, sx in ipairs({ -1, 1 }) do
    ell(g, cx + sx * ax, cy + ay, 2.6 * s, 3.4 * s, function(x, y, dx, dy)
      if o.arms and dx * sx > 1 * s then return "s" end
      if not o.arms and dy > 1.8 * s then return "s" end
      return sx > 0 and "V" or "v"
    end)
  end

  -- Kapüşon: sol üst ışık, alta bakan yüz boşluğu
  ell(g, cx, cy - 1 * s, 5.8 * s, 6 * s, function(x, y, dx, dy)
    if dx + dy < -5.5 * s then return "m" end
    return "V"
  end)
  ell(g, cx, cy + 3.5 * s, 3 * s, 1.8 * s, function() return "k" end)

  -- Asa küresi
  local orbR = (o.orbR or 2) * s
  ell(g, orbX, orbY, orbR + 0.5, orbR + 0.5, function() return o.orb or "b" end)

  UI.outline(g, "k")

  -- Kontur üstü parlak detaylar
  UI.set(g, math.floor(orbX), math.floor(orbY), o.core or "w")
  local eye = o.eye or "b"
  UI.set(g, math.floor(cx - 1.5 * s), math.floor(cy + 3.5 * s), eye)
  UI.set(g, math.floor(cx + 1.5 * s), math.floor(cy + 3.5 * s), eye)
  if s >= 0.75 then
    -- Kapüşon tepesinde parlayan rün (baklava)
    local ry = math.floor(cy - 2)
    UI.set(g, 15, ry - 1, "p"); UI.set(g, 16, ry - 1, "p")
    UI.set(g, 14, ry, "P"); UI.set(g, 17, ry, "P")
    UI.set(g, 15, ry, eye == "r" and "r" or "p"); UI.set(g, 16, ry, eye == "r" and "r" or "p")
    UI.set(g, 15, ry + 1, "p"); UI.set(g, 16, ry + 1, "p")
  end
  if o.rays then
    for i = 0, 7 do
      local a = i * math.pi / 4
      for r = orbR + 1.5, orbR + 0.5 + o.rays do
        UI.set(g, math.floor(orbX + math.cos(a) * r), math.floor(orbY + math.sin(a) * r), i % 2 == 0 and "w" or "b")
      end
    end
  end
  if o.runes then
    for i = 0, 7 do
      local a = i * math.pi / 4 + (o.rot or 0)
      local x, y = math.floor(CX + math.cos(a) * o.runes), math.floor(CY + 2 + math.sin(a) * o.runes)
      UI.set(g, x, y, "p"); UI.set(g, x + 1, y, "P"); UI.set(g, x, y + 1, "P")
    end
  end
  if o.aura then
    for i = 0, 23 do
      if (i + (o.phase or 0)) % 3 == 0 then
        local a = i * math.pi / 12
        UI.set(g, math.floor(CX + math.cos(a) * 14.5), math.floor(CY + 1.5 + math.sin(a) * 14.5), o.aura)
      end
    end
  end
  return g
end

-- top'un dolu piksellerini base'e bas
local function over(base, top)
  for y = 0, S - 1 do
    for x = 0, S - 1 do
      if top[y][x] ~= "." then base[y][x] = top[y][x] end
    end
  end
  return base
end

local tags = {}
local function tag(name, ms, list) tags[#tags + 1] = { name = name, ms = ms, frames = list } end

-- spawn: gölge havuzu açılır, rahip içinden büyüyerek yükselir
local spawn = {}
for f = 1, 8 do
  local g = UI.grid(S, S)
  if f <= 3 then
    pool(g, 3 * f + 1, 2 * f + 1)
  else
    pool(g, 11 - (f - 4), 7 - (f - 4))
    over(g, priest({ sc = 0.4 + 0.15 * (f - 4), eye = f >= 7 and "b" or "B" }))
  end
  spawn[#spawn + 1] = g
end
tag("spawn", 100, spawn)

-- idle: küre ve gözler nabız gibi parlar
local ORB = { "b", "b", "B", "b" }
local CORE = { "w", "b", "b", "w" }
local idle = {}
for f = 1, 4 do idle[f] = priest({ orb = ORB[f], core = CORE[f], eye = f == 3 and "B" or "b" }) end
tag("idle", 150, idle)

-- walk: etek dalgalanır, hafif iniş çıkış
local walk = {}
for f = 1, 6 do walk[f] = priest({ hem = f % 2, dy = (f % 3 == 0) and 1 or 0, orbY = (f % 3 == 0) and 1 or 0 }) end
tag("walk", 110, walk)

-- attack_beam (ışınlanma / patlama hattı): asa kalkar, küre büyür, 4. karede parlar
local BY = { 0, -1, -2, -2, -1, 0 }
local BR = { 2, 2, 3, 3, 2, 2 }
local RAYS = { nil, 1, 2, 4, 2, nil }
local beam = {}
for f = 1, 6 do
  beam[f] = priest({ orbY = BY[f], orbR = BR[f], rays = RAYS[f], orb = f == 4 and "w" or "b", core = f == 4 and "b" or "w" })
end
tag("attack_beam", 100, beam)

-- attack_slam (çağırma): kollar açılır, etrafında rün halkası döner
local RUNES = { nil, 8, 11, 13, 14, nil }
local slam = {}
for f = 1, 6 do
  slam[f] = priest({ arms = f >= 2 and f <= 5, runes = RUNES[f], rot = f * 0.2, eye = (f == 4) and "p" or "b" })
end
tag("attack_slam", 100, slam)

-- enrage: cüppe dikenleşir, gözler kırmızıya döner, kırmızı hale
local FL = { 1, 2, 3, 3, 2, 1 }
local EYE = { "b", "p", "r", "r", "r", "r" }
local enrage = {}
for f = 1, 6 do
  enrage[f] = priest({ flare = FL[f], eye = EYE[f], arms = f >= 3 and f <= 4, orb = f >= 3 and "r" or "b", core = "w", aura = f >= 3 and "r" or nil, phase = f })
end
tag("enrage", 100, enrage)

-- idle_p2: öfkeli hal, kırmızı küre ve dönen hale
local p2 = {}
for f = 1, 4 do p2[f] = priest({ flare = 1, eye = "r", orb = f % 2 == 1 and "r" or "R", core = "w", aura = "r", phase = f }) end
tag("idle_p2", 130, p2)

-- death: pikseller gölgeye çözülür, geriye sönen bir havuz kalır
local death = {}
for f = 1, 8 do
  local g = UI.grid(S, S)
  pool(g, math.min(5 + f * 1.5, 11) - math.max(f - 6, 0) * 2, math.min(3 + f, 8) - math.max(f - 6, 0) * 1.5)
  local p = priest({ eye = f <= 2 and "r" or "R", orb = "R", core = "r" })
  local frac = (f - 1) / 6
  for y = 0, S - 1 do
    for x = 0, S - 1 do
      if p[y][x] ~= "." then
        local h = hash(x, y)
        if h < frac then p[y][x] = "."
        elseif h < frac + 0.12 then p[y][x] = (h * 100) % 2 < 1 and "P" or "m" end
      end
    end
  end
  death[f] = over(g, p)
end
tag("death", 120, death)

UI.export(OUT, "boss_rahip", S, S, tags, { 1, 4 })
