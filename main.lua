

local cupid = require("cupid")
local w, h = 800, 600
local wallW = 120
local lx = wallW
local rx = w - wallW
local p = {}
local plat = {}
local shots = {}
local deco = {}
local bits = {}
local camY = 0
local nextY = 0
local depth = 0
local sec = 1
local broken = 0
local booms = 0
local lastPat = 0
local mFlash = 0
local shk = 0
local shkM = 0
local trimCols = {
    { 0.42, 0.45, 0.52 },
    { 0.68, 0.44, 0.28 },
    { 0.34, 0.52, 0.58 },
    { 0.64, 0.30, 0.34 }
}
local function hit(a, b)
    return a.x < b.x + b.w and a.x + a.w > b.x and a.y < b.y + b.h and a.y + a.h > b.y
end
local function spawnBits(x, y, col, n, spd)
    for _ = 1, n do
        local a = love.math.random() * math.pi * 2
        local s = (spd or 140) * (0.4 + love.math.random() * 0.9)
        local sz = love.math.random(3, 7)
        bits[#bits + 1] = {
            x = x - sz / 2,
            y = y - sz / 2,
            w = sz,
            h = sz,
            vx = math.cos(a) * s,
            vy = math.sin(a) * s - 40,
            life = 0.25 + love.math.random() * 0.28,
            max = 0.53,
            col = col
    }
  end
end
local function addShk(t, m)
    if t > shk then shk = t end
    if m > shkM then shkM = m end
end
local function addP(x, y, pw, ph, k, extra)
    local hp = 1
    if k == "h" then hp = 2 end
    if k == "e" then hp = 1 end
    local pl = {
        x = x,
        y = y,
        w = pw,
        h = ph,
        k = k,
        hp = hp,
        fl = 0,
        dx = 0
  }
    if extra then
        for key, val in pairs(extra) do
            pl[key] = val
    end
  end
    plat[#plat + 1] = pl
end
local function addDeco(y, ch)
    deco[#deco + 1] = { x = lx + 18, y = y + 20, w = 14, h = ch - 40 }
    deco[#deco + 1] = { x = rx - 32, y = y + 20, w = 14, h = ch - 40 }
    if love.math.random() < 0.7 then
        deco[#deco + 1] = { x = lx + 32, y = y + math.floor(ch * 0.5), w = rx - lx - 64, h = 10 }
  end
    if love.math.random() < 0.45 then
        local vx = love.math.random(lx + 90, rx - 110)
        deco[#deco + 1] = { x = vx, y = y, w = 8, h = ch }
  end
end
local function blowBarrel(bx, by, pw, ph)
    local cx = bx + pw / 2
    local cy = by + ph / 2
    booms = booms + 1
    addShk(0.24, 7)
    spawnBits(cx, cy, { 0.96, 0.48, 0.16 }, 16, 220)
    spawnBits(cx, cy, { 1, 0.88, 0.35 }, 10, 160)
    local rad = 84
    local pending = {}
    for j = #plat, 1, -1 do
        local pl = plat[j]
        local px = pl.x + pl.w / 2
        local py = pl.y + pl.h / 2
        local dx = px - cx
        local dy = py - cy
        if math.sqrt(dx * dx + dy * dy) <= rad then
            if pl.k == "c" or pl.k == "h" or pl.k == "g" then
                spawnBits(px, py, { 0.78, 0.48, 0.22 }, 6, 150)
                table.remove(plat, j)
                broken = broken + 1
      elseif pl.k == "e" then
                pending[#pending + 1] = { pl.x, pl.y, pl.w, pl.h }
                table.remove(plat, j)
      end
    end
  end
    for i = 1, #pending do
        local b = pending[i]
        blowBarrel(b[1], b[2], b[3], b[4])
  end
end
local function makeChunk()
    local pat = love.math.random(1, 6)
    if pat == lastPat then
        pat = (pat % 6) + 1
  end
    lastPat = pat
local y = nextY
    local sw = rx - lx
    local ch = 260
    local flip = love.math.random() < 0.5
if pat == 1 then
        ch = 250
        local lw = love.math.random(110, 175)
        local rw = love.math.random(110, 175)
        addP(lx, y + 30, lw, 18, "s")
        addP(rx - rw, y + 100, rw, 18, "s")
        local cx = lx + math.floor(sw * 0.5) - 54
        addP(cx, y + 170, 36, 36, "c")
        addP(cx + 36, y + 170, 36, 36, "e")
        addP(cx + 72, y + 170, 36, 36, love.math.random() < 0.5 and "h" or "c")
        addP(cx - 16, y + 206, 140, 16, "s")
  elseif pat == 2 then
        ch = 240
        local sideW = math.floor(sw * 0.30)
        addP(lx, y + 70, sideW, 64, "w")
        addP(rx - sideW, y + 70, sideW, 64, "w")
        local gapX = lx + sideW
        local gapW = sw - sideW * 2
        local n = math.max(2, math.floor(gapW / 36))
        local cw = math.floor(gapW / n)
        for i = 0, n - 1 do
            local k = "c"
            if i == 1 then k = (love.math.random() < 0.55) and "h" or "e" end
            addP(gapX + i * cw, y + 84, cw, 36, k)
    end
        addP(lx + 40, y + 190, 110, 16, "g", { t = 0.55, on = false, sh = 0 })
        addP(rx - 150, y + 190, 110, 16, "g", { t = 0.55, on = false, sh = 0 })
  elseif pat == 3 then
        ch = 300
        local aw = 144
        if flip then
            addP(lx, y + 20, aw, 24, "w")
            addP(lx, y + 170, aw, 24, "w")
            addP(lx + 22, y + 134, 36, 36, "c")
            addP(lx + 62, y + 134, 36, 36, "h")
            addP(lx + 42, y + 98, 36, 36, "e")
            addP(rx - 170, y + 95, 170, 18, "s")
            addP(lx + 190, y + 235, 130, 18, "g", { t = 0.55, on = false, sh = 0 })
    else
            addP(rx - aw, y + 20, aw, 24, "w")
            addP(rx - aw, y + 170, aw, 24, "w")
            addP(rx - aw + 22, y + 134, 36, 36, "h")
            addP(rx - aw + 62, y + 134, 36, 36, "c")
            addP(rx - aw + 42, y + 98, 36, 36, "e")
            addP(lx, y + 95, 170, 18, "s")
            addP(rx - 320, y + 235, 130, 18, "g", { t = 0.55, on = false, sh = 0 })
    end
  elseif pat == 4 then
        ch = 280
        local pw = 68
        local px = lx + math.floor((sw - pw) * 0.5)
        addP(px, y + 40, pw, 160, "w")
        addP(lx, y + 85, 110, 18, "s")
        addP(rx - 110, y + 135, 110, 18, "s")
        addP(lx + 120, y + 175, 36, 36, "c")
        addP(rx - 156, y + 60, 36, 36, "h")
        addP(px - 26, y + 230, pw + 52, 18, "s")
  elseif pat == 5 then
        ch = 270
        if flip then
            addP(lx, y + 35, 170, 18, "s")
            addP(lx + 170, y + 17, 36, 36, "c")
            addP(lx + math.floor(sw * 0.36), y + 125, 150, 18, "g", { t = 0.55, on = false, sh = 0 })
            addP(rx - 180, y + 210, 180, 18, "s")
            addP(rx - 216, y + 192, 36, 36, "h")
    else
            addP(rx - 170, y + 35, 170, 18, "s")
            addP(rx - 206, y + 17, 36, 36, "c")
            addP(lx + math.floor(sw * 0.34), y + 125, 150, 18, "g", { t = 0.55, on = false, sh = 0 })
            addP(lx, y + 210, 180, 18, "s")
            addP(lx + 180, y + 192, 36, 36, "h")
    end
  else
        ch = 290
        local mw = 112
        local spd1 = 95 + sec * 12
        local spd2 = 120 + sec * 14
        addP(lx + 40, y + 60, mw, 18, "m", { minX = lx + 12, maxX = rx - mw - 12, vx = spd1 })
        addP(rx - mw - 40, y + 165, mw, 18, "m", { minX = lx + 12, maxX = rx - mw - 12, vx = -spd2 })
        local cx = lx + math.floor(sw * 0.5) - 18
        addP(cx, y + 112, 36, 36, "e")
        addP(lx + 24, y + 245, 96, 18, "s")
        addP(rx - 120, y + 245, 96, 18, "s")
  end
addDeco(y, ch)
    nextY = nextY + ch
end
local function reset()
    plat = {}
    shots = {}
    deco = {}
    bits = {}
    camY = 0
    depth = 0
    sec = 1
    broken = 0
    booms = 0
    lastPat = 0
    mFlash = 0
    shk = 0
    shkM = 0
    p = {
        x = w / 2 - 12,
        y = 80,
        w = 24,
        h = 28,
        vx = 0,
        vy = 0,
        spd = 255,
        ammo = 8,
        maxAmmo = 8,
        cd = 0,
        ground = false,
        coy = 0,
        buf = 0
  }
    addP(lx + 150, 230, rx - lx - 300, 20, "s")
    nextY = 320
    while nextY < h + 500 do
        makeChunk()
  end
end
function love.load()
    w, h = love.graphics.getDimensions()
    rx = w - wallW
    cupid.input.bind("fire", { "space", "z", "j", "pad:a" })
    cupid.input.bind("reset", { "r" })
    reset()
end
function love.update(dt)
    dt = math.min(dt, 0.025)
    cupid.update(dt)
if cupid.input.pressed("reset") then
        reset()
        return
  end
mFlash = math.max(0, mFlash - dt)
    if shk > 0 then shk = math.max(0, shk - dt) end
for i = #plat, 1, -1 do
        local pl = plat[i]
        pl.dx = 0
        if pl.fl > 0 then pl.fl = math.max(0, pl.fl - dt) end
        if pl.k == "m" then
            local oldX = pl.x
            pl.x = pl.x + pl.vx * dt
            if pl.x < pl.minX then
                pl.x = pl.minX
                pl.vx = math.abs(pl.vx)
      elseif pl.x > pl.maxX then
                pl.x = pl.maxX
                pl.vx = -math.abs(pl.vx)
      end
            pl.dx = pl.x - oldX
    elseif pl.k == "g" and pl.on then
            pl.t = pl.t - dt
            pl.sh = 2
            if pl.t <= 0 then
                spawnBits(pl.x + pl.w / 2, pl.y + pl.h / 2, { 0.45, 0.50, 0.56 }, 8, 110)
                table.remove(plat, i)
      end
    end
  end
if p.ground then
        p.coy = 0.09
  else
        p.coy = math.max(0, p.coy - dt)
  end
if cupid.input.pressed("fire") then
        p.buf = 0.11
  else
        p.buf = math.max(0, p.buf - dt)
  end
p.vx = cupid.input.axis("left", "right") * p.spd
    p.x = p.x + p.vx * dt
    if p.x < lx then p.x = lx end
    if p.x + p.w > rx then p.x = rx - p.w end
for i = 1, #plat do
        local pl = plat[i]
        if pl.k == "w" and hit(p, pl) then
            if p.vx > 0 then
                p.x = pl.x - p.w
      elseif p.vx < 0 then
                p.x = pl.x + pl.w
      end
    end
  end
p.cd = math.max(0, p.cd - dt)
    if p.buf > 0 and p.coy > 0 then
        p.vy = -385
        p.ground = false
        p.coy = 0
        p.buf = 0
        p.cd = 0.15
  end
if not cupid.input.down("fire") and p.vy < -160 then
    p.vy = p.vy + 1400 * dt
  end
p.vy = p.vy + 980 * dt
if p.vy > 540 then p.vy = 540 end
if cupid.input.down("fire") and not p.ground and p.ammo > 0 and p.cd <= 0 then
    p.ammo = p.ammo - 1
    p.cd = 0.13
    mFlash = 0.05
    if p.vy > -120 then p.vy = -120 end
    shots[#shots + 1] = { x = p.x + p.w / 2 - 3, y = p.y + p.h, w = 6, h = 14, vy = 650, life = 0.65 }
  end
local prevBot = p.y + p.h
local prevTop = p.y
p.y = p.y + p.vy * dt
p.ground = false
for i = 1, #plat do
    local pl = plat[i]
    if hit(p, pl) then
        if p.vy >= 0 and prevBot <= pl.y + 9 then
            p.y = pl.y - p.h
            p.vy = 0
            p.ground = true
            p.ammo = p.maxAmmo
            if pl.k == "m" then
                p.x = p.x + pl.dx
                if p.x < lx then p.x = lx end
                if p.x + p.w > rx then p.x = rx - p.w end
        elseif pl.k == "g" then
                pl.on = true
        end
      elseif pl.k == "w" and p.vy < 0 and prevTop >= pl.y + pl.h - 8 then
            p.y = pl.y + pl.h
            p.vy = 0
      end
    end
  end
for i = #shots, 1, -1 do
    local b = shots[i]
    b.y = b.y + b.vy * dt
    b.life = b.life - dt
    local rm = b.life <= 0
    if not rm then
        for j = #plat, 1, -1 do
            local pl = plat[j]
            if hit(b, pl) then
                rm = true
                if pl.k == "c" or pl.k == "h" then
                    pl.hp = pl.hp - 1
                    pl.fl = 0.07
                    if pl.hp <= 0 then
                        spawnBits(pl.x + pl.w / 2, pl.y + pl.h / 2, pl.k == "h" and { 0.56, 0.30, 0.22 } or { 0.76, 0.44, 0.18 }, 8, 150)
                        table.remove(plat, j)
                        broken = broken + 1
                        addShk(0.06, 2)
            end
          elseif pl.k == "e" then
                    local bx, by, bw, bh = pl.x, pl.y, pl.w, pl.h
                    table.remove(plat, j)
                    blowBarrel(bx, by, bw, bh)
          end
                break
        end
      end
    end
    if rm then table.remove(shots, i) end
  end
for i = #bits, 1, -1 do
    local b = bits[i]
    b.vy = b.vy + 520 * dt
    b.x = b.x + b.vx * dt
    b.y = b.y + b.vy * dt
    b.life = b.life - dt
    if b.life <= 0 then table.remove(bits, i) end
  end
if p.y - 180 > camY then camY = p.y - 180 end
local d = math.floor(camY / 10)
if d > depth then depth = d end
sec = 1 + math.floor(depth / 250)
while nextY < camY + h + 450 do
    makeChunk()
  end
for i = #plat, 1, -1 do
    if plat[i].y + plat[i].h < camY - 140 then
        table.remove(plat, i)
    end
  end
for i = #deco, 1, -1 do
    if deco[i].y + deco[i].h < camY - 140 then
        table.remove(deco, i)
    end
  end




