-- Bumerang (16x16, 4 kare dönüş): ahşap çeyrek yay gövde, dirsekte altın şerit; kareler 90° döndürülmüş hali.
-- Çalıştırma: aseprite -b --script-param out=<klasör> --script boomerang.lua

local OUT = app.params["out"]
dofile(OUT .. "/../ui/ui_common.lua")

local S = 16

-- Merkezi sağ altta olan çeyrek halka; uçlara doğru incelir. Dış kenar açık, iç kenar koyu ahşap.
local function body()
  local g = UI.grid(S, S)
  for y = 0, S - 1 do
    for x = 0, S - 1 do
      local dx, dy = 14 - (x + 0.5), 14 - (y + 0.5)
      if dx > 0 and dy > 0 then
        local d = math.sqrt(dx * dx + dy * dy)
        local a = math.deg(math.atan(dy, dx)) -- 0: üst uç, 90: sol uç
        local taper = math.max(0, 1 - math.min(a, 90 - a) / 25)
        if d >= 7 + taper * 2.2 and d <= 10.6 then
          g[y][x] = (d > 9.4) and "n" or "N"
          if math.abs(a - 45) < 5 then g[y][x] = (d > 9.4) and "y" or "o" end
        end
      end
    end
  end
  return UI.outline(g, "k")
end

-- Saat yönünde 90° döndürür: (x, y) → (S-1-y, x)
local function rotate(g)
  local r = UI.grid(S, S)
  for y = 0, S - 1 do
    for x = 0, S - 1 do r[x][S - 1 - y] = g[y][x] end
  end
  return r
end

local frames = { body() }
for i = 2, 4 do frames[i] = rotate(frames[i - 1]) end

UI.export(OUT, "boomerang", S, S, { { name = "spin", frames = frames, ms = 50 } }, { 1, 4 })
