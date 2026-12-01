-- Oyuncu karakteri "Büyücü" (32x32): yukarıdan bakış, sivri şapka (tepeden halka halka), mavi cüppe, beyaz sakal;
-- sağ elinde ucu kristalli asa. Yüz alta bakar (asker.png gibi); kristal sol altta (oyundaki FirePoint).
-- Çalıştırma: aseprite -b --script-param out=<klasör> --script buyucu.lua

local OUT = app.params["out"]
dofile(OUT .. "/../ui/ui_common.lua")
-- Cüppe ve şapka gölge tonları yalnız bu karaktere özel
UI.P.v = "1e3f7a"
UI.P.m = "62289a"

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

local g = UI.grid(S, S)

-- Asa (izleyicinin solu): tahta sap, el, altta parlayan kristal
UI.rect(g, 6, 7, 2, 20, "N")
UI.rect(g, 5, 18, 4, 2, "n")
ell(g, 7, 28, 2.5, 2.5, function(_, _, dx, dy) return (dx + dy < -1) and "w" or "b" end)
UI.set(g, 7, 29, "B")

-- Cüppe omuzları ve diğer el (avucunda kıvılcım)
ell(g, 16, 16, 9.5, 7, function(_, _, dx, dy)
  if dx + dy < -6 then return "b" end
  if dx + dy > 3 then return "v" end
  return "B"
end)
UI.rect(g, 23, 21, 3, 2, "n")
UI.set(g, 24, 23, "y")

-- Sakal şapkanın önünden (yüz tarafı) taşar
ell(g, 16, 21, 3, 2.5, function(_, _, dx, _) return (dx > 1) and "c" or "w" end)

-- Sivri şapka tepeden: geniş mor kenar, altın bant, sivri uç arkaya (üste) kayık
ell(g, 16, 12.5, 7, 6, function(_, _, dx, dy) return (dx + dy > 4) and "m" or "P" end)
ell(g, 16, 11.5, 4.5, 4, function() return "y" end)
ell(g, 16, 11, 3.5, 3, function(_, _, dx, dy) return (dx + dy > 1) and "P" or "p" end)
ell(g, 16, 9.5, 1.5, 1.5, function() return "w" end)

UI.outline(g, "k")
UI.export(OUT, "buyucu", S, S, { { name = "idle", frames = { g }, ms = 100 } }, { 1, 4 })
