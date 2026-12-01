-- Oyuncu karakteri "Şövalye" (32x32): yukarıdan bakış, sorguçlu miğfer, kırmızı cübbe, çelik omuzluk; sağ elinde tabanca, sol kolunda kalkan.
-- Yüz alta bakar (asker.png gibi); namlu ucu sol altta (oyundaki FirePoint).
-- Çalıştırma: aseprite -b --script-param out=<klasör> --script sovalye.lua

local OUT = app.params["out"]
dofile(OUT .. "/../ui/ui_common.lua")

local S = 32

-- Elips içi: fn(x, y, dx, dy) renk döner
local function ell(g, cx, cy, rx, ry, fn)
  for y = 0, S - 1 do
    for x = 0, S - 1 do
      local dx, dy = x + 0.5 - cx, y + 0.5 - cy
      if (dx / rx) ^ 2 + (dy / ry) ^ 2 <= 1 then g[y][x] = fn(x, y, dx, dy) end
    end
  end
end

-- Sol üst ışık, sağ alt gölge
local function steel(_, _, dx, dy)
  if dx + dy < -6 then return "w" end
  if dx + dy > 4 then return "S" end
  return "s"
end

local g = UI.grid(S, S)

-- Tabancalı kol (izleyicinin solu): kol, eldiven, namlu
UI.rect(g, 6, 17, 3, 5, "S")
UI.rect(g, 6, 21, 3, 2, "s")
UI.rect(g, 6, 23, 3, 3, "X")
UI.rect(g, 7, 26, 2, 3, "k")
UI.set(g, 7, 24, "b")

-- Gövde: kırmızı cübbe, çelik omuzluklar (miğferden ayrı okunsun)
ell(g, 16, 16, 10, 7, function(_, _, dx, dy) return (dx + dy > 3) and "R" or "r" end)
ell(g, 7.5, 15, 3.5, 3.5, function(_, _, dx, dy) return (dx + dy > 1) and "S" or "s" end)
ell(g, 24.5, 15, 3.5, 3.5, function(_, _, dx, dy) return (dx + dy > 1) and "S" or "s" end)

-- Kalkan (izleyicinin sağı): mavi, altın kenar ve haç
ell(g, 24, 22, 4.5, 5.5, function(_, _, dx, dy)
  if (dx / 4.5) ^ 2 + (dy / 5.5) ^ 2 > 0.6 then return "o" end
  return "B"
end)
UI.rect(g, 23, 19, 2, 7, "y")
UI.rect(g, 21, 21, 6, 2, "y")

-- Miğfer: yuvarlak kubbe, ortasında mavi sorguç, altta (yüzde) vizör yarığı
ell(g, 16, 12, 6, 6, steel)
UI.rect(g, 15, 5, 2, 9, "b")
UI.rect(g, 16, 6, 1, 8, "B")
UI.rect(g, 13, 16, 6, 1, "X")
UI.set(g, 12, 15, "S")
UI.set(g, 19, 15, "S")

UI.outline(g, "k")
UI.export(OUT, "sovalye", S, S, { { name = "idle", frames = { g }, ms = 100 } }, { 1, 4 })
