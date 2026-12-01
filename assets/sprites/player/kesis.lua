-- Oyuncu karakteri "Işın Keşişi" (32x32): yukarıdan bakış, kapüşonlu kahve cübbe, krem iç giysi; yüz kapüşon gölgesinde.
-- Sol elinde ışın kılıcı kabzası, kısa mor bıçak (yörüngedeki kılıçlarla aynı mor). Yüz alta bakar; kabza ucu oyundaki FirePoint.
-- Çalıştırma: aseprite -b --script-param out=<klasör> --script kesis.lua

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

-- Kahve kumaş: sol üst ışık, sağ alt gölge
local function robe(_, _, dx, dy)
  if dx + dy < -9 then return "n" end
  if dx + dy > 5 then return "z" end
  return "N"
end

local g = UI.grid(S, S)

-- Kılıçlı kol (izleyicinin solu): geniş yen, el, gri kabza, kısa mor bıçak
UI.rect(g, 5, 15, 4, 6, "N")
UI.rect(g, 5, 15, 1, 6, "n")
UI.rect(g, 6, 21, 3, 1, "n")
UI.rect(g, 6, 22, 2, 4, "s")
UI.rect(g, 7, 22, 1, 4, "S")
UI.rect(g, 6, 23, 2, 1, "S")
UI.rect(g, 6, 26, 2, 5, "P")
UI.rect(g, 6, 26, 1, 4, "p")

-- Gövde: kahve cübbe, önde krem iç giysi ve kemer
ell(g, 16, 17, 10, 7, robe)
UI.rect(g, 15, 18, 2, 6, "c")
UI.rect(g, 12, 21, 8, 1, "O")

-- Boş kol (izleyicinin sağı): yen ve el
UI.rect(g, 24, 15, 3, 6, "z")
UI.rect(g, 24, 21, 3, 1, "n")

-- Kapüşon: krem kenarlı kahve, altta (yüzde) karanlık açıklık
-- Omuza düşen gölge halkası kapüşonu cübbeden ayırır
ell(g, 16, 12.5, 7.5, 7.5, function() return "k" end)
ell(g, 16, 12, 6.5, 6.5, robe)
-- Arkada sivri kapüşon ucu ve ortadan inen dikiş kıvrımı kumaş olduğunu belli eder
UI.rect(g, 15, 4, 2, 2, "N")
UI.set(g, 15, 4, "n")
UI.rect(g, 16, 6, 1, 6, "z")
ell(g, 16, 15.5, 4, 3, function() return "n" end)
ell(g, 16, 15.5, 3, 2.2, function(_, _, _, dy) return (dy < -0.5) and "z" or "k" end)

UI.outline(g, "k")
UI.export(OUT, "kesis", S, S, { { name = "idle", frames = { g }, ms = 100 } }, { 1, 4 })
