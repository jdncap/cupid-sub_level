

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
end
  


function love.draw()
    local tc = trimCols[((sec - 1) % #trimCols) + 1]
love.graphics.clear(0.08, 0.08, 0.10)
local ox, oy = 0, 0
    if shk > 0 then
        ox = (love.math.random() - 0.5) * shkM * 2
        oy = (love.math.random() - 0.5) * shkM * 2
  end
  
love.graphics.push()
    love.graphics.translate(ox, -camY + oy)
love.graphics.setColor(0.12, 0.12, 0.15)
    for i = 1, #deco do
        local d = deco[i]
        love.graphics.rectangle("fill", d.x, d.y, d.w, d.h)
  end
  
local firstMark = math.max(1000, math.floor(camY / 1000) * 1000)
    for my = firstMark, camY + h + 1000, 1000 do
        love.graphics.setColor(tc[1], tc[2], tc[3], 0.3)
        love.graphics.rectangle("fill", lx, my, rx - lx, 2)
  end
  
for i = 1, #plat do
        local pl = plat[i]
        local sx = 0
        if pl.k == "g" and pl.on then
            sx = (love.math.random() - 0.5) * 4
    end
        if pl.fl > 0 then
            love.graphics.setColor(1, 1, 1)
            love.graphics.rectangle("fill", pl.x + sx, pl.y, pl.w, pl.h)
    elseif pl.k == "w" then
            love.graphics.setColor(0.18, 0.18, 0.22)
            love.graphics.rectangle("fill", pl.x, pl.y, pl.w, pl.h)
            love.graphics.setColor(tc[1], tc[2], tc[3])
            love.graphics.rectangle("line", pl.x, pl.y, pl.w, pl.h)
    elseif pl.k == "m" then
            love.graphics.setColor(0.24, 0.44, 0.52)
            love.graphics.rectangle("fill", pl.x, pl.y, pl.w, pl.h)
            love.graphics.setColor(0.75, 0.90, 0.95, 0.7)
            love.graphics.rectangle("line", pl.x, pl.y, pl.w, pl.h)
    elseif pl.k == "g" then
            love.graphics.setColor(pl.on and { 0.58, 0.38, 0.28 } or { 0.34, 0.36, 0.40 })
            love.graphics.rectangle("fill", pl.x + sx, pl.y, pl.w, pl.h)
            love.graphics.setColor(0.14, 0.14, 0.16)
            for gx = pl.x + 12, pl.x + pl.w - 16, 20 do
                love.graphics.rectangle("fill", gx + sx, pl.y + 4, 8, pl.h - 8)
      end
      
    elseif pl.k == "e" then
            love.graphics.setColor(0.76, 0.20, 0.18)
            love.graphics.rectangle("fill", pl.x, pl.y, pl.w, pl.h)
            love.graphics.setColor(0.95, 0.76, 0.22)
            love.graphics.rectangle("fill", pl.x + 6, pl.y + 12, pl.w - 12, 12)
            love.graphics.setColor(1, 0.85, 0.65, 0.65)
            love.graphics.rectangle("line", pl.x, pl.y, pl.w, pl.h)
    elseif pl.k == "c" then
            love.graphics.setColor(0.76, 0.44, 0.18)
            love.graphics.rectangle("fill", pl.x, pl.y, pl.w, pl.h)
            love.graphics.setColor(0.32, 0.17, 0.08)
            love.graphics.rectangle("line", pl.x + 5, pl.y + 5, pl.w - 10, pl.h - 10)
            love.graphics.setColor(0.92, 0.72, 0.48, 0.6)
            love.graphics.rectangle("line", pl.x, pl.y, pl.w, pl.h)
    elseif pl.k == "h" then
            love.graphics.setColor(0.56, 0.30, 0.22)
            love.graphics.rectangle("fill", pl.x, pl.y, pl.w, pl.h)
            if pl.hp == 1 then
                love.graphics.setColor(0.12, 0.08, 0.08)
                love.graphics.rectangle("fill", pl.x + 12, pl.y + 12, pl.w - 24, pl.h - 24)
      else
                love.graphics.setColor(0.78, 0.56, 0.44)
                love.graphics.rectangle("line", pl.x + 6, pl.y + 6, pl.w - 12, pl.h - 12)
      end
      
            love.graphics.setColor(0.9, 0.78, 0.72, 0.65)
            love.graphics.rectangle("line", pl.x, pl.y, pl.w, pl.h)
    else
            love.graphics.setColor(0.30, 0.32, 0.37)
            love.graphics.rectangle("fill", pl.x, pl.y, pl.w, pl.h)
            love.graphics.setColor(0.70, 0.74, 0.80, 0.45)
            love.graphics.rectangle("line", pl.x, pl.y, pl.w, pl.h)
    end
  end

  
for i = 1, #bits do
        local b = bits[i]
        love.graphics.setColor(b.col[1], b.col[2], b.col[3], b.life / b.max)
        love.graphics.rectangle("fill", b.x, b.y, b.w, b.h)
  end
love.graphics.setColor(1, 0.88, 0.38)
    for i = 1, #shots do
        local b = shots[i]
        love.graphics.rectangle("fill", b.x, b.y, b.w, b.h)
  end
  
if mFlash > 0 then
        love.graphics.setColor(1, 0.96, 0.75)
        love.graphics.rectangle("fill", p.x + 4, p.y + p.h, p.w - 8, 8)
  end
love.graphics.setColor(0.78, 0.92, 0.85)
    love.graphics.rectangle("fill", p.x, p.y, p.w, p.h)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", p.x, p.y, p.w, p.h)
love.graphics.pop()
love.graphics.setColor(0.14, 0.14, 0.17)
    love.graphics.rectangle("fill", 0, 0, lx, h)
    love.graphics.rectangle("fill", rx, 0, wallW, h)
    love.graphics.setColor(tc[1], tc[2], tc[3])
    love.graphics.rectangle("fill", lx - 3, 0, 3, h)
    love.graphics.rectangle("fill", rx, 0, 3, h)
for my = firstMark, camY + h + 1000, 1000 do
        local sy = my - camY
        if sy > -20 and sy < h + 20 then
            love.graphics.setColor(tc[1], tc[2], tc[3])
            love.graphics.rectangle("fill", lx - 14, sy, 11, 2)
            love.graphics.print(math.floor(my / 10) .. "m", 16, sy - 7)
    end
  end

  
love.graphics.setColor(1, 1, 1)
    love.graphics.print("depth " .. depth .. "m", 14, 14)
    love.graphics.print("sec " .. sec, 14, 34)
    love.graphics.print("charge " .. p.ammo .. "/" .. p.maxAmmo, 14, 54)
    love.graphics.print("crates " .. broken, 14, 74)
    love.graphics.print("blasts " .. booms, 14, 94)
end


local foes = {}
local eb = {}
local hstop = 0
local kills = 0
local dead = false
local spawnY = 380
local function init3()
    foes = {}
    eb = {}
    hstop = 0
    kills = 0
    dead = false
    spawnY = 380
    p.hp = 4
    p.maxHp = 4
    p.inv = 0
end


local function addFoe(k, x, y, extra)
    local f = {
        k = k,
        x = x,
        y = y,
        w = 24,
        h = 24,
        hp = 2,
        fl = 0,
        vx = 0,
        vy = 0,
        cd = 1.4
  }
    if k == "d" then
        f.w, f.h = 26, 20
        f.hp = 2
        f.vx = (love.math.random() < 0.5 and -1 or 1) * (85 + sec * 10)
  elseif k == "n" then
        f.w, f.h = 22, 22
        f.hp = 3
  elseif k == "t" then
        f.w, f.h = 18, 22
        f.hp = 2
        f.cd = 1.0 + love.math.random() * 0.9
  elseif k == "k" then
        f.w, f.h = 22, 16
        f.hp = 1
        f.vx = (love.math.random() < 0.5 and -1 or 1) * (60 + sec * 8)
  end
    if extra then
        for key, val in pairs(extra) do
            f[key] = val
    end
  end
  
    foes[#foes + 1] = f
end


local function clearSpot(x, y, fw, fh)
    local box = { x = x, y = y, w = fw, h = fh }
    for i = 1, #plat do
        if hit(box, plat[i]) then return false end
  end
    return true
end
local function spawnBand(y)
    local placed = false
    for i = 1, #plat do
        local pl = plat[i]
        if pl.k == "s" and pl.w >= 90 and pl.y >= y and pl.y < y + 230 then
            if love.math.random() < 0.5 then
                local fx = pl.x + math.floor((pl.w - 22) * 0.5)
                if clearSpot(fx, pl.y - 16, 22, 16) then
                    addFoe("k", fx, pl.y - 16, { minX = pl.x + 2, maxX = pl.x + pl.w - 2 })
                    placed = true
                    break
        end
      end
    end
  end
local r = love.math.random()
    if r < 0.38 then
        for _ = 1, 6 do
            local fx = love.math.random(lx + 30, rx - 56)
            local fy = love.math.random(y + 20, y + 190)
            if clearSpot(fx, fy, 26, 20) then
                addFoe("d", fx, fy)
                break
      end
    end
  elseif r < 0.72 then
        for _ = 1, 6 do
            local fx = love.math.random(lx + 30, rx - 52)
            local fy = love.math.random(y + 25, y + 195)
            if clearSpot(fx, fy, 22, 22) then
                addFoe("n", fx, fy)
                break
      end
    end
  else
        local leftSide = love.math.random() < 0.5
        local tx = leftSide and lx or (rx - 18)
        local ty = love.math.random(y + 30, y + 185)
        if clearSpot(tx, ty, 18, 22) then
            addFoe("t", tx, ty, { dir = leftSide and 1 or -1 })
    end
  end
if not placed and love.math.random() < 0.45 then
        for _ = 1, 6 do
            local fx = love.math.random(lx + 30, rx - 56)
            local fy = love.math.random(y + 25, y + 195)
            if clearSpot(fx, fy, 22, 22) then
                addFoe(love.math.random() < 0.5 and "d" or "n", fx, fy)
                break
      end
    end
  end
end


local function hurt()
    if p.inv > 0 or dead then return end
    p.hp = p.hp - 1
    p.inv = 1.05
    hstop = 0.06
    addShk(0.22, 7)
    spawnBits(p.x + p.w / 2, p.y + p.h / 2, { 0.95, 0.28, 0.30 }, 12, 190)
    if p.hp <= 0 then
        dead = true
  end
end


local load2 = love.load
function love.load()
    load2()
    init3()
end
local upd2 = love.update
function love.update(dt)
    if p.hp == nil then init3() end
if dead then
        cupid.update(dt)
        if cupid.input.pressed("reset") then
            reset()
            init3()
    end
        return
  end
  
if hstop > 0 then
        cupid.update(dt)
        if cupid.input.pressed("reset") then
            reset()
            init3()
            return
    end
        hstop = math.max(0, hstop - math.min(dt, 0.025))
        return
  end
local prevBot = p.y + p.h
    local prevBooms = booms
    local bar = {}
    for i = 1, #plat do
        local pl = plat[i]
        if pl.k == "e" then
            bar[#bar + 1] = { pl = pl, cx = pl.x + pl.w / 2, cy = pl.y + pl.h / 2 }
    end
  end

  
for i = #shots, 1, -1 do
        local b = shots[i]
        for j = #foes, 1, -1 do
            local f = foes[j]
            if hit(b, f) then
                f.hp = f.hp - 1
                f.fl = 0.08
                if f.hp <= 0 then
                    spawnBits(f.x + f.w / 2, f.y + f.h / 2, { 0.92, 0.34, 0.34 }, 10, 170)
                    table.remove(foes, j)
                    kills = kills + 1
                    addShk(0.08, 3)
        end
                table.remove(shots, i)
                break
      end
    end
  end

  
upd2(dt)
if p.hp == nil then
        init3()
        return
  end
local step = math.min(dt, 0.025)
    p.inv = math.max(0, p.inv - step)
if booms > prevBooms then
        local live = {}
        for i = 1, #plat do live[plat[i]] = true end
        for i = 1, #bar do
            if not live[bar[i].pl] then
                local cx, cy = bar[i].cx, bar[i].cy
                for j = #foes, 1, -1 do
                    local f = foes[j]
                    local dx = (f.x + f.w / 2) - cx
                    local dy = (f.y + f.h / 2) - cy
                    if math.sqrt(dx * dx + dy * dy) <= 88 then
                        spawnBits(f.x + f.w / 2, f.y + f.h / 2, { 0.92, 0.32, 0.32 }, 8, 160)
                        table.remove(foes, j)
                        kills = kills + 1
          end
        end
      end
    end
  end

  
while spawnY < camY + h + 420 do
        spawnBand(spawnY)
        spawnY = spawnY + 230
  end
for i = #foes, 1, -1 do
        local f = foes[i]
        if f.fl > 0 then f.fl = math.max(0, f.fl - step) end
if f.k == "d" then
            f.x = f.x + f.vx * step
            if f.x < lx + 6 then
                f.x = lx + 6
                f.vx = math.abs(f.vx)
      elseif f.x + f.w > rx - 6 then
                f.x = rx - 6 - f.w
                f.vx = -math.abs(f.vx)
      end
    elseif f.k == "k" then
            f.x = f.x + f.vx * step
            if f.minX and f.x < f.minX then
                f.x = f.minX
                f.vx = math.abs(f.vx)
      elseif f.maxX and f.x + f.w > f.maxX then
                f.x = f.maxX - f.w
                f.vx = -math.abs(f.vx)
      end
    elseif f.k == "t" then
            f.cd = f.cd - step
            if f.cd <= 0 and f.y > camY - 20 and f.y < camY + h + 20 then
                f.cd = math.max(1.15, 2.0 - sec * 0.08)
                local dir = f.dir or -1
                eb[#eb + 1] = {
                    x = (dir == 1) and (f.x + f.w) or (f.x - 10),
                    y = f.y + f.h / 2 - 4,
                    w = 10,
                    h = 8,
                    vx = dir * (220 + sec * 18),
                    life = 2.6
        }
      end
    end

    
if hit(p, f) then
            local stomp = (p.y + p.h > prevBot or p.vy > 0) and (prevBot <= f.y + f.h * 0.55)
            if stomp and f.k ~= "n" then
                p.vy = -345
                p.ground = false
                p.ammo = p.maxAmmo
                hstop = 0.05
                addShk(0.11, 4)
                spawnBits(f.x + f.w / 2, f.y + f.h / 2, { 0.96, 0.72, 0.25 }, 10, 170)
                table.remove(foes, i)
                kills = kills + 1
      else
                hurt()
      end
    elseif f.y + f.h < camY - 140 then
            table.remove(foes, i)
    end
  end
for i = #eb, 1, -1 do
        local b = eb[i]
        b.x = b.x + b.vx * step
        b.life = b.life - step
        local rm = b.life <= 0 or b.x + b.w < lx or b.x > rx
        if not rm and hit(b, p) then
            rm = true
            hurt()
    end
        if not rm then
            for j = 1, #plat do
                if plat[j].k == "w" and hit(b, plat[j]) then
                    rm = true
                    break
        end
      end
    end
        if rm then table.remove(eb, i) end
  end
end
local draw2 = love.draw
function love.draw()
    draw2()
local ox, oy = 0, 0
    if shk > 0 then
        ox = (love.math.random() - 0.5) * shkM * 2
        oy = (love.math.random() - 0.5) * shkM * 2
  end
  
love.graphics.setScissor(lx, 0, rx - lx, h)
    love.graphics.push()
    love.graphics.translate(ox, -camY + oy)
for i = 1, #foes do
        local f = foes[i]
        if f.fl > 0 then
            love.graphics.setColor(1, 1, 1)
            love.graphics.rectangle("fill", f.x, f.y, f.w, f.h)
    elseif f.k == "d" then
            love.graphics.setColor(0.86, 0.28, 0.34)
            love.graphics.rectangle("fill", f.x, f.y, f.w, f.h)
            love.graphics.setColor(1, 0.85, 0.5)
            love.graphics.rectangle("fill", f.x + 6, f.y + 6, f.w - 12, 6)
    elseif f.k == "n" then
            love.graphics.setColor(0.68, 0.22, 0.22)
            love.graphics.rectangle("fill", f.x, f.y, f.w, f.h)
            love.graphics.setColor(1, 0.38, 0.22)
            love.graphics.rectangle("fill", f.x + 5, f.y + 5, f.w - 10, f.h - 10)
            love.graphics.setColor(1, 0.85, 0.65, 0.6)
            love.graphics.rectangle("line", f.x, f.y, f.w, f.h)
    elseif f.k == "t" then
            love.graphics.setColor(0.42, 0.62, 0.36)
            love.graphics.rectangle("fill", f.x, f.y, f.w, f.h)
            love.graphics.setColor(0.95, 0.9, 0.6)
            love.graphics.rectangle("line", f.x, f.y, f.w, f.h)
    else
            love.graphics.setColor(0.76, 0.52, 0.22)
            love.graphics.rectangle("fill", f.x, f.y, f.w, f.h)
            love.graphics.setColor(1, 0.9, 0.6, 0.65)
            love.graphics.rectangle("line", f.x, f.y, f.w, f.h)
    end
  end


  
love.graphics.setColor(1, 0.36, 0.38)
    for i = 1, #eb do
        local b = eb[i]
        love.graphics.rectangle("fill", b.x, b.y, b.w, b.h)
  end
if p.inv and p.inv > 0 and math.floor(love.timer.getTime() * 18) % 2 == 0 then
        love.graphics.setColor(0.95, 0.30, 0.32, 0.75)
        love.graphics.rectangle("fill", p.x, p.y, p.w, p.h)
  end
love.graphics.pop()
    love.graphics.setScissor()
love.graphics.setColor(1, 1, 1)
    love.graphics.print("hp " .. (p.hp or 4) .. "/" .. (p.maxHp or 4), 14, 114)
    love.graphics.print("kills " .. kills, 14, 134)
if dead then
        love.graphics.setColor(0, 0, 0, 0.72)
        love.graphics.rectangle("fill", 0, 0, w, h)
        love.graphics.setColor(1, 0.35, 0.35)
        love.graphics.printf("DOWN  -  PRESS R TO RETRY", 0, h / 2 - 12, w, "center")
  end
end



local drops = {}
local pops = {}
local tr = {}
local pts = 0
local shd = 0
local cmb = 0
local maxCmb = 0
local magT = 0
local ovT = 0
local trCd = 0
local lastD = 0
local wasG = false
local function addPop(x, y, txt, col)
pops[#pops + 1] = {
x = x,
y = y,
txt = txt,
col = col or { 1, 1, 1 },
t = 0.78,
max = 0.78
    }
  end
local function addDrop(k, x, y)
local sz = (k == "s") and 8 or ((k == "b") and 11 or 14)
drops[#drops + 1] = {
k = k,
x = x - sz / 2,
y = y - sz / 2,
w = sz,
h = sz,
vx = love.math.random(-115, 115),
vy = love.math.random(-220, -90),
life = 11,
pulled = false
    }
  end


local function spawnLoot(x, y, n, bigC, itemC)
for _ = 1, n do
local k = (love.math.random() < bigC) and "b" or "s"
addDrop(k, x, y)
    end
if love.math.random() < itemC then
local r = love.math.random()
if r < 0.42 then
addDrop("h", x, y)
      elseif r < 0.76 then
addDrop("c", x, y)
      else
addDrop("m", x, y)
      end
    end
  end


local function init4()
drops = {}
pops = {}
tr = {}
pts = 0
shd = 0
cmb = 0
maxCmb = 0
magT = 0
ovT = 0
trCd = 0
lastD = depth
wasG = false
p.c4 = true
  end
local load3 = love.load
function love.load()
load3()
init4()
  end


local upd3 = love.update
function love.update(dt)
if not p.c4 then init4() end
local wasDead = dead
local wasHstop = hstop > 0
local prevHp = p.hp or 4
local prevAmmo = p.ammo or 0
local snapF = {}
local snapP = {}
if not wasDead and not wasHstop then
    for i = 1, #foes do
        local f = foes[i]
        snapF[i] = { ref = f, x = f.x + f.w / 2, y = f.y + f.h / 2, b = f.y + f.h, k = f.k }
      end
    for i = 1, #plat do
        local pl = plat[i]
        if pl.k == "c" or pl.k == "h" or pl.k == "e" then
            snapP[#snapP + 1] = { ref = pl, x = pl.x + pl.w / 2, y = pl.y + pl.h / 2, b = pl.y + pl.h, k = pl.k }
        end
      end
    end

  
upd3(dt)
if not p.c4 then
    init4()
    return
    end
if dead then return end
local step = math.min(dt, 0.025)
if ovT > 0 then
    ovT = math.max(0, ovT - step)
    if p.ammo < prevAmmo then
        p.ammo = p.maxAmmo
        spawnBits(p.x + p.w / 2, p.y + p.h, { 1, 0.90, 0.30 }, 3, 95)
      end
    end
if magT > 0 then
    magT = math.max(0, magT - step)
    end
if depth > lastD then
    pts = pts + (depth - lastD)
    lastD = depth
    end
if not wasDead and not wasHstop then
    local liveF = {}
    for i = 1, #foes do liveF[foes[i]] = true end
    for i = 1, #snapF do
        local s = snapF[i]
        if not liveF[s.ref] and s.b >= camY - 125 then
            cmb = cmb + 1
            if cmb > maxCmb then maxCmb = cmb end
            local mult = 1 + math.floor(cmb / 3) * 0.5
            local g = math.floor(30 * mult)
            pts = pts + g
            local count = 1 + math.min(3, math.floor(cmb / 3))
            spawnLoot(s.x, s.y, count, math.min(0.45, cmb * 0.06), 0.15)
            addPop(s.x - 16, s.y - 10, "+" .. g, cmb >= 3 and { 1, 0.88, 0.32 } or { 0.95, 0.95, 0.95 })
        end
      end

    
local liveP = {}
    for i = 1, #plat do liveP[plat[i]] = true end
    for i = 1, #snapP do
        local s = snapP[i]
        if not liveP[s.ref] and s.b >= camY - 125 then
            if s.k == "e" then
                cmb = cmb + 1
                if cmb > maxCmb then maxCmb = cmb end
                pts = pts + 25
                spawnLoot(s.x, s.y, 2, 0.35, 0.18)
                addPop(s.x - 18, s.y - 12, "BLAST!", { 1, 0.58, 0.22 })
          elseif s.k == "h" then
                pts = pts + 15
                spawnLoot(s.x, s.y, 2, 0.22, 0.14)
          else
                pts = pts + 10
                spawnLoot(s.x, s.y, love.math.random() < 0.65 and 1 or 2, 0.08, 0.08)
          end
        end
      end
    end

  
if p.hp < prevHp then
    if cmb >= 3 then
        addPop(p.x - 14, p.y - 16, "CHAIN LOST", { 0.95, 0.34, 0.34 })
      end
    cmb = 0
    elseif p.ground and not wasG then
    if cmb >= 3 then
        local bon = cmb * 25
        pts = pts + bon
        if cmb >= 8 then
            if p.hp < p.maxHp then
                p.hp = p.hp + 1
                addPop(p.x - 24, p.y - 20, "x" .. cmb .. " +1 HP!", { 0.35, 0.96, 0.62 })
          else
                shd = shd + 4
                addPop(p.x - 24, p.y - 20, "x" .. cmb .. " +4 SHD", { 1, 0.88, 0.32 })
          end
            shd = shd + 3
            addShk(0.14, 4)
        elseif cmb >= 5 then
            shd = shd + 2
            addPop(p.x - 22, p.y - 18, "x" .. cmb .. " +2 SHD", { 1, 0.88, 0.32 })
            addShk(0.09, 3)
        else
            shd = shd + 1
            addPop(p.x - 20, p.y - 16, "x" .. cmb .. " +" .. bon, { 0.52, 0.92, 0.96 })
        end
      end
    cmb = 0
    end
  
wasG = p.ground
trCd = math.max(0, trCd - step)
if trCd <= 0 and (p.vy > 360 or p.vy < -280 or ovT > 0) then
    trCd = 0.035
    local col = (ovT > 0) and { 1, 0.88, 0.32 } or ((p.vy < -280) and { 0.45, 0.95, 0.85 } or { 0.68, 0.82, 0.78 })
    tr[#tr + 1] = { x = p.x, y = p.y, w = p.w, h = p.h, a = 0.42, col = col }
    end
for i = #tr, 1, -1 do
    tr[i].a = tr[i].a - step * 2.6
    if tr[i].a <= 0 then table.remove(tr, i) end
    end
for i = #drops, 1, -1 do
    local d = drops[i]
    d.life = d.life - step
    if d.k == "s" or d.k == "b" then
        local px = p.x + p.w / 2
        local py = p.y + p.h / 2
        local dx = px - (d.x + d.w / 2)
        local dy = py - (d.y + d.h / 2)
        local dist = math.sqrt(dx * dx + dy * dy)
        local rad = (magT > 0) and 460 or 96
        if dist < rad and dist > 0.1 then
            local pull = (magT > 0) and 520 or 320
            d.vx = (dx / dist) * pull
            d.vy = (dy / dist) * pull
            d.pulled = true
        else
            d.pulled = false
        end
      end
    
if not d.pulled then
        d.vy = math.min(460, d.vy + 540 * step)
        d.vx = d.vx * (1 - math.min(1, step * 2.4))
      end
local prevB = d.y + d.h
    d.x = d.x + d.vx * step
    d.y = d.y + d.vy * step
    if d.x < lx + 2 then d.x = lx + 2; d.vx = math.abs(d.vx) * 0.5 end
    if d.x + d.w > rx - 2 then d.x = rx - 2 - d.w; d.vx = -math.abs(d.vx) * 0.5 end
if not d.pulled and d.vy >= 0 then
        for j = 1, #plat do
            local pl = plat[j]
            if d.x + d.w > pl.x and d.x < pl.x + pl.w then
                if prevB <= pl.y + 10 and d.y + d.h >= pl.y then
                    d.y = pl.y - d.h
                    if d.vy > 90 then
                        d.vy = -d.vy * 0.35
              else
                        d.vy = 0
              end
                    d.vx = d.vx * 0.68
                    break
            end
          end
        end
      end

      
if hit(p, d) then
        if d.k == "s" then
            shd = shd + 1
            pts = pts + 15
            spawnBits(d.x + d.w / 2, d.y + d.h / 2, { 0.32, 0.92, 0.88 }, 4, 95)
        elseif d.k == "b" then
            shd = shd + 3
            pts = pts + 45
            spawnBits(d.x + d.w / 2, d.y + d.h / 2, { 1, 0.86, 0.28 }, 6, 120)
            addPop(d.x - 8, d.y - 8, "+3 SHD", { 1, 0.88, 0.32 })
        elseif d.k == "h" then
            if p.hp < p.maxHp then
                p.hp = p.hp + 1
                addPop(p.x - 8, p.y - 14, "+1 HP", { 1, 0.38, 0.48 })
          else
                pts = pts + 75
                addPop(p.x - 10, p.y - 14, "+75 PTS", { 1, 0.62, 0.68 })
          end
            spawnBits(d.x + d.w / 2, d.y + d.h / 2, { 1, 0.35, 0.45 }, 8, 130)
        elseif d.k == "c" then
            p.ammo = p.maxAmmo
            ovT = 4.5
            addPop(p.x - 20, p.y - 14, "OVERDRIVE", { 1, 0.90, 0.28 })
            spawnBits(d.x + d.w / 2, d.y + d.h / 2, { 1, 0.90, 0.28 }, 10, 145)
        elseif d.k == "m" then
            magT = 6.0
            addPop(p.x - 14, p.y - 14, "MAGNET", { 0.32, 0.86, 1 })
            spawnBits(d.x + d.w / 2, d.y + d.h / 2, { 0.32, 0.86, 1 }, 10, 145)
        end
        table.remove(drops, i)
      elseif d.life <= 0 or d.y + d.h < camY - 140 then
        table.remove(drops, i)
      end
    end

    
for i = #pops, 1, -1 do
    local pp = pops[i]
    pp.y = pp.y - 46 * step
    pp.t = pp.t - step
    if pp.t <= 0 then table.remove(pops, i) end
    end
  end
local draw3 = love.draw
function love.draw()
draw3()
if not dead then
    local ox, oy = 0, 0
    if shk > 0 then
        ox = (love.math.random() - 0.5) * shkM * 2
        oy = (love.math.random() - 0.5) * shkM * 2
      end
love.graphics.setScissor(lx, 0, rx - lx, h)
    love.graphics.push()
    love.graphics.translate(ox, -camY + oy)
for i = 1, #tr do
        local t = tr[i]
        love.graphics.setColor(t.col[1], t.col[2], t.col[3], t.a)
        love.graphics.rectangle("fill", t.x, t.y, t.w, t.h)
      end
if ovT > 0 then
        love.graphics.setColor(1, 0.90, 0.28)
        love.graphics.rectangle("line", p.x - 2, p.y - 2, p.w + 4, p.h + 4)
      end
for i = 1, #drops do
        local d = drops[i]
        if d.k == "s" then
            love.graphics.setColor(0.30, 0.92, 0.86)
            love.graphics.rectangle("fill", d.x, d.y, d.w, d.h)
            love.graphics.setColor(0.88, 1, 1)
            love.graphics.rectangle("line", d.x, d.y, d.w, d.h)
        elseif d.k == "b" then
            love.graphics.setColor(1, 0.82, 0.22)
            love.graphics.rectangle("fill", d.x, d.y, d.w, d.h)
            love.graphics.setColor(1, 0.98, 0.78)
            love.graphics.rectangle("line", d.x, d.y, d.w, d.h)
        elseif d.k == "h" then
            love.graphics.setColor(0.92, 0.24, 0.34)
            love.graphics.rectangle("fill", d.x, d.y, d.w, d.h)
            love.graphics.setColor(1, 1, 1)
            love.graphics.rectangle("fill", d.x + 5, d.y + 3, 4, 8)
            love.graphics.rectangle("fill", d.x + 3, d.y + 5, 8, 4)
        elseif d.k == "c" then
            love.graphics.setColor(0.96, 0.82, 0.18)
            love.graphics.rectangle("fill", d.x, d.y, d.w, d.h)
            love.graphics.setColor(0.18, 0.14, 0.08)
            love.graphics.rectangle("fill", d.x + 4, d.y + 4, 6, 6)
            love.graphics.setColor(1, 1, 0.8)
            love.graphics.rectangle("line", d.x, d.y, d.w, d.h)
        else
            love.graphics.setColor(0.24, 0.74, 0.96)
            love.graphics.rectangle("fill", d.x, d.y, d.w, d.h)
            love.graphics.setColor(1, 1, 1)
            love.graphics.rectangle("line", d.x + 3, d.y + 3, 8, 8)
        end
      end

      
for i = 1, #pops do
        local pp = pops[i]
        love.graphics.setColor(pp.col[1], pp.col[2], pp.col[3], pp.t / pp.max)
        love.graphics.print(pp.txt, pp.x, pp.y)
      end
love.graphics.pop()
    love.graphics.setScissor()
    end
  
local hx = rx + 12
love.graphics.setColor(1, 1, 1)
love.graphics.print("pts " .. pts, hx, 14)
love.graphics.setColor(0.32, 0.94, 0.88)
love.graphics.print("shd " .. shd, hx, 34)
love.graphics.setColor(0.82, 0.84, 0.90)
love.graphics.print("top x" .. maxCmb, hx, 54)
if cmb > 0 then
    love.graphics.setColor(0.20, 0.22, 0.28)
    love.graphics.rectangle("fill", hx, 80, wallW - 24, 34)
    love.graphics.setColor(cmb >= 5 and { 1, 0.84, 0.26 } or { 0.36, 0.92, 0.86 })
    love.graphics.rectangle("line", hx, 80, wallW - 24, 34)
    love.graphics.print("CHAIN x" .. cmb, hx + 8, 90)
    end
local by = 128
if ovT > 0 then
    love.graphics.setColor(1, 0.90, 0.28)
    love.graphics.print("OVERDRIVE", hx, by)
    love.graphics.setColor(0.22, 0.22, 0.26)
    love.graphics.rectangle("fill", hx, by + 18, wallW - 24, 8)
    love.graphics.setColor(1, 0.90, 0.28)
    love.graphics.rectangle("fill", hx, by + 18, (wallW - 24) * (ovT / 4.5), 8)
    by = by + 36
    end
if magT > 0 then
    love.graphics.setColor(0.32, 0.86, 1)
    love.graphics.print("MAGNET", hx, by)
    love.graphics.setColor(0.22, 0.22, 0.26)
    love.graphics.rectangle("fill", hx, by + 18, wallW - 24, 8)
    love.graphics.setColor(0.32, 0.86, 1)
    love.graphics.rectangle("fill", hx, by + 18, (wallW - 24) * (magT / 6.0), 8)
    end
if dead then
    love.graphics.setColor(0.88, 0.90, 0.95)
    love.graphics.printf("PTS: " .. pts .. "   SHARDS: " .. shd .. "   TOP CHAIN: x" .. maxCmb, 0, h / 2 + 18, w, "center")
    end
  end


local gates = {}
local waves = {}
local c5 = {}
local uPool = {
{ id = "wide", name = "WIDE BLAST", desc = "+6 shot width" },
{ id = "wave", name = "STOMP WAVE", desc = "shockwave on stomp" },
{ id = "cell", name = "EXTRA CELL", desc = "+3 max charge" },
{ id = "twin", name = "SIDE JETS", desc = "add angled side bolts" },
{ id = "pull", name = "DEEP PULL", desc = "+75 shard pull range" },
{ id = "shld", name = "AEGIS PLATE", desc = "+1 shield (recharges)" },
{ id = "hull", name = "PATCH KIT", desc = "+1 max hp, heal +2" }
}
local function init5()
gates = {}
waves = {}
c5 = {
open = false,
picks = {},
nextLock = 350,
lockNum = 0,
gateY = 920,
flash = 0,
wide = 0,
wave = 0,
twin = 0,
pull = 0,
shld = 0,
maxShld = 0,
mods = 0
  }
p.c5 = true
end
local function cardRect(i)
local cw = 172
local ch = 128
local gap = 18
local sx = math.floor((w - (cw * 3 + gap * 2)) * 0.5)
return {
x = sx + (i - 1) * (cw + gap),
y = math.floor(h * 0.5 - ch * 0.5 + 16),
w = cw,
h = ch
  }
end

local function openLock()
c5.open = true
c5.lockNum = c5.lockNum + 1
c5.flash = 0.32
eb = {}
if c5.maxShld > 0 and c5.shld < c5.maxShld then
c5.shld = c5.maxShld
  end
local bag = {}
for i = 1, #uPool do bag[i] = uPool[i] end
for i = #bag, 2, -1 do
local j = love.math.random(1, i)
bag[i], bag[j] = bag[j], bag[i]
  end
c5.picks = { bag[1], bag[2], bag[3] }
end


local function applyPick(u)
if not u then return end
if u.id == "wide" then
c5.wide = c5.wide + 1
  elseif u.id == "wave" then
c5.wave = c5.wave + 1
  elseif u.id == "cell" then
p.maxAmmo = p.maxAmmo + 3
p.ammo = p.maxAmmo
  elseif u.id == "twin" then
c5.twin = math.min(2, c5.twin + 1)
  elseif u.id == "pull" then
c5.pull = c5.pull + 1
  elseif u.id == "shld" then
c5.maxShld = c5.maxShld + 1
c5.shld = c5.maxShld
  elseif u.id == "hull" then
p.maxHp = p.maxHp + 1
p.hp = math.min(p.maxHp, p.hp + 2)
  end
c5.mods = c5.mods + 1
c5.open = false
c5.picks = {}
p.inv = math.max(p.inv or 0, 0.85)
p.ammo = p.maxAmmo
addPop(p.x - 18, p.y - 18, u.name, { 0.42, 0.96, 0.82 })
spawnBits(p.x + p.w / 2, p.y + p.h / 2, { 0.42, 0.96, 0.82 }, 12, 165)
end
local function addGate(y)
local kind = (sec >= 2 and love.math.random() < 0.48) and "s" or "c"
if kind == "c" then
gates[#gates + 1] = {
k = "c",
y = y,
h = 10,
st = "off",
t = 1.0 + love.math.random() * 0.9
    }
  else
local gw = math.max(84, 118 - sec * 6)
local gx = love.math.random(lx + 24, rx - gw - 24)
local spd = 85 + sec * 14
gates[#gates + 1] = {
k = "s",
y = y,
h = 10,
gx = gx,
gw = gw,
vx = (love.math.random() < 0.5 and -1 or 1) * spd
    }
  end
end

local function gateHit()
if (p.inv or 0) > 0 or dead then return end
if c5.shld > 0 then
c5.shld = c5.shld - 1
p.inv = 1.15
hstop = 0.05
addShk(0.15, 5)
spawnBits(p.x + p.w / 2, p.y + p.h / 2, { 0.32, 0.88, 1 }, 14, 185)
addPop(p.x - 14, p.y - 16, "SHIELD!", { 0.35, 0.90, 1 })
  else
hurt()
  end
end

local load4 = love.load
function love.load()
load4()
cupid.input.bind("p1", { "1" })
cupid.input.bind("p2", { "2" })
cupid.input.bind("p3", { "3" })
init5()
end
local mp4 = love.mousepressed
function love.mousepressed(x, y, btn)
if mp4 then mp4(x, y, btn) end
if c5.open and btn == 1 then
for i = 1, #c5.picks do
if cupid.pointInside(cardRect(i), x, y) then
applyPick(c5.picks[i])
return
      end
    end
  end
end


local upd4 = love.update
function love.update(dt)
if not p.c5 then init5() end
if c5.open then
    cupid.update(dt)
    if c5.flash > 0 then c5.flash = math.max(0, c5.flash - math.min(dt, 0.025)) end
    if cupid.input.pressed("p1") then applyPick(c5.picks[1])
    elseif cupid.input.pressed("p2") then applyPick(c5.picks[2])
    elseif cupid.input.pressed("p3") then applyPick(c5.picks[3])
    elseif cupid.input.pressed("reset") then
        reset()
        init3()
        init4()
        init5()
    end
    return
  end
  
local prevHp = p.hp or 4
local prevCmb = cmb
local prevKills = kills
local prevDead = dead
local step = math.min(dt, 0.025)
for i = #shots, 1, -1 do
    local b = shots[i]
    if b.vx then
        b.x = b.x + b.vx * step
        if b.x < lx or b.x + b.w > rx then
            table.remove(shots, i)
      end
    end
  end

  
upd4(dt)
if not p.c5 then
    init5()
    return
  end

  
if c5.shld > 0 and p.hp < prevHp then
    p.hp = prevHp
    dead = prevDead
    cmb = prevCmb
    c5.shld = c5.shld - 1
    p.inv = 1.15
    spawnBits(p.x + p.w / 2, p.y + p.h / 2, { 0.32, 0.88, 1 }, 14, 185)
    addPop(p.x - 14, p.y - 16, "SHIELD!", { 0.35, 0.90, 1 })
  end

  
if dead then return end
if c5.flash > 0 then c5.flash = math.max(0, c5.flash - step) end
local newSide = {}
for i = 1, #shots do
    local b = shots[i]
    if not b.m5 then
        b.m5 = true
        if c5.wide > 0 then
            local addW = c5.wide * 6
            b.x = b.x - addW * 0.5
            b.w = b.w + addW
      end
        if c5.twin > 0 and not b.side then
            local angSpd = 125
            newSide[#newSide + 1] = { x = b.x, y = b.y, w = 5, h = 11, vx = -angSpd, vy = 620, life = 0.52, m5 = true, side = true }
            newSide[#newSide + 1] = { x = b.x + b.w - 5, y = b.y, w = 5, h = 11, vx = angSpd, vy = 620, life = 0.52, m5 = true, side = true }
            if c5.twin >= 2 then
                newSide[#newSide + 1] = { x = b.x, y = b.y, w = 4, h = 10, vx = -220, vy = 580, life = 0.45, m5 = true, side = true }
                newSide[#newSide + 1] = { x = b.x + b.w - 4, y = b.y, w = 4, h = 10, vx = 220, vy = 580, life = 0.45, m5 = true, side = true }
        end
      end
    end
  end


  
for i = 1, #newSide do
    shots[#shots + 1] = newSide[i]
  end

  
if c5.wave > 0 and kills > prevKills and p.vy == -345 then
    local maxR = 115 + c5.wave * 42
    waves[#waves + 1] = {
        cx = p.x + p.w / 2,
        y = p.y + p.h - 4,
        r = 16,
        maxR = maxR,
        h = 16,
        life = 0.24,
        max = 0.24
    }
    addShk(0.14, 5)
  end

  
for i = #waves, 1, -1 do
    local wv = waves[i]
    wv.life = wv.life - step
    wv.r = wv.r + (wv.maxR / wv.max) * step
    local box = { x = wv.cx - wv.r, y = wv.y - wv.h * 0.5, w = wv.r * 2, h = wv.h }
for j = #foes, 1, -1 do
        local f = foes[j]
        if hit(box, f) then
            spawnBits(f.x + f.w / 2, f.y + f.h / 2, { 0.45, 0.96, 0.85 }, 8, 175)
            addDrop("s", f.x + f.w / 2, f.y + f.h / 2)
            table.remove(foes, j)
            kills = kills + 1
            cmb = cmb + 1
            if cmb > maxCmb then maxCmb = cmb end
            pts = pts + 35
      end
    end

    
for j = #plat, 1, -1 do
        local pl = plat[j]
        if (pl.k == "c" or pl.k == "h") and hit(box, pl) then
            spawnBits(pl.x + pl.w / 2, pl.y + pl.h / 2, { 0.78, 0.48, 0.22 }, 6, 150)
            addDrop("s", pl.x + pl.w / 2, pl.y + pl.h / 2)
            table.remove(plat, j)
            broken = broken + 1
            pts = pts + 12
      end
    end
if wv.life <= 0 then table.remove(waves, i) end
  end
if c5.pull > 0 and magT <= 0 then
    local px = p.x + p.w / 2
    local py = p.y + p.h / 2
    local rad = 96 + c5.pull * 75
    for i = 1, #drops do
        local d = drops[i]
        if (d.k == "s" or d.k == "b") and not d.pulled then
            local dx = px - (d.x + d.w / 2)
            local dy = py - (d.y + d.h / 2)
            local dist = math.sqrt(dx * dx + dy * dy)
            if dist < rad and dist > 0.1 then
                d.x = d.x + (dx / dist) * 340 * step
                d.y = d.y + (dy / dist) * 340 * step
        end
      end
    end
  end

  
while c5.gateY < camY + h + 440 do
    addGate(c5.gateY)
    c5.gateY = c5.gateY + math.max(300, 440 - sec * 18)
  end

  
for i = #gates, 1, -1 do
    local g = gates[i]
    if g.k == "c" then
        g.t = g.t - step
        if g.t <= 0 then
            if g.st == "off" then
                g.st = "warn"
                g.t = 0.82
        elseif g.st == "warn" then
                g.st = "on"
                g.t = 0.95
        else
                g.st = "off"
                g.t = math.max(1.15, 1.85 - sec * 0.08)
        end
      end
        if g.st == "on" then
            local beam = { x = lx + 12, y = g.y, w = rx - lx - 24, h = g.h }
            if hit(p, beam) then gateHit() end
      end
    else
        g.gx = g.gx + g.vx * step
        if g.gx < lx + 18 then
            g.gx = lx + 18
            g.vx = math.abs(g.vx)
      elseif g.gx + g.gw > rx - 18 then
            g.gx = rx - 18 - g.gw
            g.vx = -math.abs(g.vx)
      end
        local lBeam = { x = lx + 12, y = g.y, w = math.max(0, g.gx - (lx + 12)), h = g.h }
        local rBeam = { x = g.gx + g.gw, y = g.y, w = math.max(0, (rx - 12) - (g.gx + g.gw)), h = g.h }
        if (lBeam.w > 0 and hit(p, lBeam)) or (rBeam.w > 0 and hit(p, rBeam)) then
            gateHit()
      end
    end
    
    if g.y + g.h < camY - 140 then
        table.remove(gates, i)
    end
  end
  
if depth >= c5.nextLock then
    c5.nextLock = c5.nextLock + 350
    openLock()
  end
end


local draw4 = love.draw
function love.draw()
draw4()
local ox, oy = 0, 0
if shk > 0 then
    ox = (love.math.random() - 0.5) * shkM * 2
    oy = (love.math.random() - 0.5) * shkM * 2
  end
  
if not dead then
    love.graphics.setScissor(lx, 0, rx - lx, h)
    love.graphics.push()
    love.graphics.translate(ox, -camY + oy)
for i = 1, #gates do
        local g = gates[i]
        love.graphics.setColor(0.28, 0.30, 0.36)
        love.graphics.rectangle("fill", lx, g.y - 4, 14, g.h + 8)
        love.graphics.rectangle("fill", rx - 14, g.y - 4, 14, g.h + 8)
        love.graphics.setColor(0.75, 0.78, 0.84)
        love.graphics.rectangle("line", lx, g.y - 4, 14, g.h + 8)
        love.graphics.rectangle("line", rx - 14, g.y - 4, 14, g.h + 8)
if g.k == "c" then
            if g.st == "warn" then
                if math.floor(love.timer.getTime() * 16) % 2 == 0 then
                    love.graphics.setColor(1, 0.78, 0.22, 0.85)
                    love.graphics.rectangle("fill", lx + 14, g.y + 4, rx - lx - 28, 2)
          end
        elseif g.st == "on" then
                love.graphics.setColor(0.98, 0.20, 0.26, 0.88)
                love.graphics.rectangle("fill", lx + 14, g.y, rx - lx - 28, g.h)
                love.graphics.setColor(1, 0.88, 0.88)
                love.graphics.rectangle("fill", lx + 14, g.y + 3, rx - lx - 28, g.h - 6)
        end
      else
            local lw = math.max(0, g.gx - (lx + 14))
            local rx0 = g.gx + g.gw
            local rw = math.max(0, (rx - 14) - rx0)
            love.graphics.setColor(0.95, 0.24, 0.42, 0.9)
            if lw > 0 then love.graphics.rectangle("fill", lx + 14, g.y, lw, g.h) end
            if rw > 0 then love.graphics.rectangle("fill", rx0, g.y, rw, g.h) end
            love.graphics.setColor(1, 0.90, 0.94)
            if lw > 0 then love.graphics.rectangle("fill", lx + 14, g.y + 3, lw, g.h - 6) end
            if rw > 0 then love.graphics.rectangle("fill", rx0, g.y + 3, rw, g.h - 6) end
            love.graphics.setColor(0.45, 0.95, 0.85)
            love.graphics.rectangle("fill", g.gx - 3, g.y - 3, 3, g.h + 6)
            love.graphics.rectangle("fill", rx0, g.y - 3, 3, g.h + 6)
      end
    end

    
for i = 1, #waves do
        local wv = waves[i]
        local a = wv.life / wv.max
        love.graphics.setColor(0.35, 0.96, 0.84, a * 0.75)
        love.graphics.rectangle("fill", wv.cx - wv.r, wv.y - wv.h * 0.5, wv.r * 2, wv.h)
        love.graphics.setColor(1, 1, 1, a)
        love.graphics.rectangle("line", wv.cx - wv.r, wv.y - wv.h * 0.5, wv.r * 2, wv.h)
    end
if c5.shld > 0 then
        love.graphics.setColor(0.32, 0.88, 1)
        love.graphics.rectangle("line", p.x - 4, p.y - 4, p.w + 8, p.h + 8)
    end
love.graphics.pop()
    love.graphics.setScissor()
  end

  
local rem = math.max(0, c5.nextLock - depth)
love.graphics.setColor(0.76, 0.82, 0.90)
love.graphics.print("lock " .. rem .. "m", 14, 154)
if c5.maxShld > 0 then
    love.graphics.setColor(0.35, 0.90, 1)
    love.graphics.print("shld " .. c5.shld .. "/" .. c5.maxShld, 14, 174)
  end
if c5.mods > 0 then
    love.graphics.setColor(0.42, 0.96, 0.82)
    love.graphics.print("mods " .. c5.mods, 14, 194)
  end
if c5.flash > 0 then
    love.graphics.setColor(0.42, 0.96, 0.82, c5.flash * 0.8)
    love.graphics.rectangle("fill", lx, 0, rx - lx, h)
  end
  
if c5.open then
    love.graphics.setColor(0, 0, 0, 0.78)
    love.graphics.rectangle("fill", 0, 0, w, h)
love.graphics.setColor(0.42, 0.96, 0.82)
    love.graphics.printf("AIRLOCK " .. c5.lockNum .. "  -  PICK MODULE (1-3 OR CLICK)", 0, h * 0.5 - 102, w, "center")
local mx, my = love.mouse.getPosition()
    for i = 1, #c5.picks do
        local u = c5.picks[i]
        local r = cardRect(i)
        local hov = cupid.pointInside(r, mx, my)
        love.graphics.setColor(hov and { 0.22, 0.26, 0.34 } or { 0.14, 0.16, 0.20 })
        love.graphics.rectangle("fill", r.x, r.y, r.w, r.h)
        love.graphics.setColor(hov and { 1, 0.90, 0.35 } or { 0.42, 0.96, 0.82 })
        love.graphics.rectangle("line", r.x, r.y, r.w, r.h)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("[" .. i .. "] " .. u.name, r.x + 8, r.y + 26, r.w - 16, "center")
        love.graphics.setColor(0.76, 0.82, 0.88)
        love.graphics.printf(u.desc, r.x + 8, r.y + 68, r.w - 16, "center")
    end
  end
end


local meta = {
shd = 0,
bestD = 0,
bestP = 0,
bestC = 0,
runs = 0,
hp = 0,
cell = 0,
mag = 0,
greed = 0,
boot = "pulse",
hasSpread = false,
hasBeam = false,
hasAegis = false
}
local c6 = {
st = "title",
prevSt = "title",
beams = {},
banked = false,
earned = 0,
bonShd = 0,
newBest = false,
msg = "",
msgT = 0,
msgCol = { 0.42, 0.96, 0.82 }
}
local function loadMeta()
local sv = cupid.load("sub_meta", nil)
if type(sv) == "table" then
for k, v in pairs(sv) do
if meta[k] ~= nil then meta[k] = v end
    end
  end
end


local function saveMeta()
cupid.save("sub_meta", meta)
end
local function setMsg(txt, col)
c6.msg = txt
c6.msgT = 1.6
c6.msgCol = col or { 0.42, 0.96, 0.82 }
end


local shop = {
{
id = "hp",
name = "HULL PLATE",
desc = "+1 start max hp",
cost = function() return 25 + meta.hp * 20 end,
maxed = function() return meta.hp >= 4 end,
tag = function() return "LV " .. meta.hp .. "/4" end,
buy = function() meta.hp = meta.hp + 1 end
  },
{
id = "cell",
name = "CAPACITOR",
desc = "+2 start charge",
cost = function() return 20 + meta.cell * 20 end,
maxed = function() return meta.cell >= 4 end,
tag = function() return "LV " .. meta.cell .. "/4" end,
buy = function() meta.cell = meta.cell + 1 end
  },
{
id = "mag",
name = "SHARD COIL",
desc = "+40 pull range",
cost = function() return 20 + meta.mag * 18 end,
maxed = function() return meta.mag >= 4 end,
tag = function() return "LV " .. meta.mag .. "/4" end,
buy = function() meta.mag = meta.mag + 1 end
  },
{
id = "greed",
name = "SCAVENGER",
desc = "+20% run shards",
cost = function() return 30 + meta.greed * 25 end,
maxed = function() return meta.greed >= 4 end,
tag = function() return "LV " .. meta.greed .. "/4" end,
buy = function() meta.greed = meta.greed + 1 end
  },
{
id = "spread",
name = "SPREAD BOOT",
desc = "3-way cone blast",
cost = function() return 55 end,
maxed = function() return meta.hasSpread end,
tag = function()
if meta.boot == "spread" then return "EQUIPPED" end
return meta.hasSpread and "EQUIP" or "55 SHD"
    end,
buy = function()
meta.hasSpread = true
meta.boot = "spread"
    end,
equip = function()
meta.boot = (meta.boot == "spread") and "pulse" or "spread"
    end
  },
{
id = "beam",
name = "HEAVY BEAM",
desc = "piercing rail bolt",
cost = function() return 85 end,
maxed = function() return meta.hasBeam end,
tag = function()
if meta.boot == "beam" then return "EQUIPPED" end
return meta.hasBeam and "EQUIP" or "85 SHD"
    end,
buy = function()
meta.hasBeam = true
meta.boot = "beam"
    end,
equip = function()
meta.boot = (meta.boot == "beam") and "pulse" or "beam"
    end
  },
{
id = "aegis",
name = "START AEGIS",
desc = "begin with 1 shield",
cost = function() return 75 end,
maxed = function() return meta.hasAegis end,
tag = function() return meta.hasAegis and "ACTIVE" or "75 SHD" end,
buy = function() meta.hasAegis = true end
  }
}
local function btnRect(y, bw, bh)
bw = bw or 220
bh = bh or 44
return { x = math.floor(w * 0.5 - bw * 0.5), y = y, w = bw, h = bh }
end

local function shopRect(i)
local cols = 4
local cw = 166
local ch = 122
local gap = 14
local row = math.floor((i - 1) / cols)
local col = (i - 1) % cols
local rc = (row == 0) and 4 or (#shop - 4)
local sx = math.floor((w - (rc * cw + (rc - 1) * gap)) * 0.5)
return { x = sx + col * (cw + gap), y = 146 + row * (ch + 18), w = cw, h = ch }
end
local function cycleBoot()
local list = { "pulse" }
if meta.hasSpread then list[#list + 1] = "spread" end
if meta.hasBeam then list[#list + 1] = "beam" end
if #list == 1 then
setMsg("UNLOCK BOOTS IN WORKSHOP", { 1, 0.86, 0.30 })
return
  end
local idx = 1
for i = 1, #list do
if list[i] == meta.boot then idx = i; break end
  end
meta.boot = list[(idx % #list) + 1]
saveMeta()
end


local function applyMeta()
p.maxHp = 4 + meta.hp
p.hp = p.maxHp
p.maxAmmo = 8 + meta.cell * 2
p.ammo = p.maxAmmo
if meta.hasAegis then
c5.maxShld = c5.maxShld + 1
c5.shld = c5.maxShld
  end
c6.beams = {}
c6.banked = false
c6.earned = 0
c6.bonShd = 0
c6.newBest = false
p.c6 = true
end


local function startRun()
reset()
init3()
init4()
init5()
applyMeta()
c6.st = "play"
end
local function fireBeam()
local bw = 10 + c5.wide * 5
local bx = p.x + p.w * 0.5 - bw * 0.5
local by = p.y + p.h
local bh = 185
for i = 1, #plat do
    local pl = plat[i]
    if (pl.k == "w" or pl.k == "s" or pl.k == "m") and pl.y >= by then
        if bx + bw > pl.x and bx < pl.x + pl.w then
            local distY = pl.y - by
            if distY < bh then bh = distY end
      end
    end
  end

  
if bh < 14 then bh = 14 end
local box = { x = bx, y = by, w = bw, h = bh }
c6.beams[#c6.beams + 1] = { x = bx, y = by, w = bw, h = bh, life = 0.14, max = 0.14 }
addShk(0.08, 3)
for j = #foes, 1, -1 do
    local f = foes[j]
    if hit(box, f) then
        f.hp = f.hp - 2
        f.fl = 0.09
        if f.hp <= 0 then
            local fx, fy = f.x + f.w * 0.5, f.y + f.h * 0.5
            spawnBits(fx, fy, { 0.38, 0.94, 1 }, 10, 175)
            table.remove(foes, j)
            kills = kills + 1
            cmb = cmb + 1
            if cmb > maxCmb then maxCmb = cmb end
            local mult = 1 + math.floor(cmb / 3) * 0.5
            local g = math.floor(30 * mult)
            pts = pts + g
            spawnLoot(fx, fy, 1 + math.min(3, math.floor(cmb / 3)), math.min(0.45, cmb * 0.06), 0.15)
            addPop(fx - 16, fy - 10, "+" .. g, { 0.42, 0.96, 1 })
      end
    end
  end

  
local hitBars = {}
for j = #plat, 1, -1 do
    local pl = plat[j]
    if (pl.k == "c" or pl.k == "h" or pl.k == "e") and hit(box, pl) then
        if pl.k == "e" then
            hitBars[#hitBars + 1] = { pl.x, pl.y, pl.w, pl.h }
            table.remove(plat, j)
      else
            pl.hp = pl.hp - 2
            pl.fl = 0.08
            if pl.hp <= 0 then
                local px, py = pl.x + pl.w * 0.5, pl.y + pl.h * 0.5
                spawnBits(px, py, pl.k == "h" and { 0.56, 0.30, 0.22 } or { 0.76, 0.44, 0.18 }, 8, 150)
                table.remove(plat, j)
                broken = broken + 1
                pts = pts + (pl.k == "h" and 15 or 10)
                spawnLoot(px, py, pl.k == "h" and 2 or 1, 0.14, 0.10)
        end
      end
    end
  end

  
for i = 1, #hitBars do
    local b = hitBars[i]
    local cx, cy = b[1] + b[3] * 0.5, b[2] + b[4] * 0.5
    blowBarrel(b[1], b[2], b[3], b[4])
    cmb = cmb + 1
    if cmb > maxCmb then maxCmb = cmb end
    pts = pts + 25
    spawnLoot(cx, cy, 2, 0.35, 0.18)
    addPop(cx - 18, cy - 12, "BLAST!", { 1, 0.58, 0.22 })
    for j = #foes, 1, -1 do
        local f = foes[j]
        local dx = (f.x + f.w * 0.5) - cx
        local dy = (f.y + f.h * 0.5) - cy
        if math.sqrt(dx * dx + dy * dy) <= 88 then
            spawnBits(f.x + f.w * 0.5, f.y + f.h * 0.5, { 0.92, 0.32, 0.32 }, 8, 160)
            table.remove(foes, j)
            kills = kills + 1
            pts = pts + 30
      end
    end
  end
end


local load5 = love.load
function love.load()
load5()
loadMeta()
cupid.input.bind("go", { "return", "pad:a" })
cupid.input.bind("back", { "escape", "b", "pad:b" })
applyMeta()
c6.st = "title"
end


local rs5 = love.resize
function love.resize(nw, nh)
if rs5 then rs5(nw, nh) end
w, h = nw, nh
rx = w - wallW
end

local mp5 = love.mousepressed
function love.mousepressed(x, y, btn)
if btn ~= 1 then return end
if c6.st == "play" then
    if mp5 then mp5(x, y, btn) end
    return
  end
if c6.st == "title" then
    if cupid.pointInside(btnRect(318, 224, 48), x, y) then
        startRun()
    elseif cupid.pointInside(btnRect(378, 224, 42), x, y) then
        c6.prevSt = "title"
        c6.st = "shop"
    elseif cupid.pointInside(btnRect(432, 224, 38), x, y) then
        cycleBoot()
    end
  elseif c6.st == "shop" then
    local backB = { x = 24, y = 22, w = 112, h = 36 }
    if cupid.pointInside(backB, x, y) then
        c6.st = c6.prevSt
        return
    end
    
    for i = 1, #shop do
        if cupid.pointInside(shopRect(i), x, y) then
            local it = shop[i]
            if it.maxed() then
                if it.equip then
                    it.equip()
                    saveMeta()
                    setMsg("BOOT: " .. meta.boot:upper(), { 0.42, 0.96, 0.82 })
          end
        else
                local pr = it.cost()
                if meta.shd >= pr then
                    meta.shd = meta.shd - pr
                    it.buy()
                    saveMeta()
                    setMsg("INSTALLED " .. it.name, { 0.42, 0.96, 0.82 })
          else
                    setMsg("NEED " .. pr .. " SHARDS", { 1, 0.36, 0.38 })
          end
        end
            return
      end
    end
    
  elseif c6.st == "over" then
    if cupid.pointInside(btnRect(344, 224, 46), x, y) then
        startRun()
    elseif cupid.pointInside(btnRect(402, 224, 42), x, y) then
        c6.prevSt = "over"
        c6.st = "shop"
    elseif cupid.pointInside(btnRect(456, 224, 36), x, y) then
        c6.st = "title"
    end
  end
end


local upd5 = love.update
function love.update(dt)
local step = math.min(dt, 0.025)
if c6.msgT > 0 then c6.msgT = math.max(0, c6.msgT - step) end
if c6.st == "title" then
    cupid.update(dt)
    if cupid.input.pressed("go") or cupid.input.pressed("fire") then
        startRun()
    end
    return
  end
if c6.st == "shop" then
    cupid.update(dt)
    if cupid.input.pressed("back") then
        c6.st = c6.prevSt
    end
    return
  end
  
if c6.st == "over" then
    cupid.update(dt)
    if cupid.input.pressed("reset") or cupid.input.pressed("go") then
        startRun()
    elseif cupid.input.pressed("back") then
        c6.st = "title"
    end
    return
  end

  
if not p.c6 then applyMeta() end
upd5(dt)
if not p.c6 then
    applyMeta()
    return
  end

  
if dead then
    if not c6.banked then
        c6.bonShd = math.floor(shd * meta.greed * 0.20)
        c6.earned = shd + c6.bonShd
        meta.shd = meta.shd + c6.earned
        meta.runs = meta.runs + 1
        if depth > meta.bestD then meta.bestD = depth; c6.newBest = true end
        if pts > meta.bestP then meta.bestP = pts; c6.newBest = true end
        if maxCmb > meta.bestC then meta.bestC = maxCmb end
        saveMeta()
        c6.banked = true
        c6.st = "over"
    end
    return
  end
  
if c5.open then return end
for i = #c6.beams, 1, -1 do
    c6.beams[i].life = c6.beams[i].life - step
    if c6.beams[i].life <= 0 then table.remove(c6.beams, i) end
  end
  
local addS = {}
for i = #shots, 1, -1 do
    local b = shots[i]
    if not b.b6 and not b.side then
        b.b6 = true
        if meta.boot == "spread" then
            b.life = 0.42
            p.cd = 0.18
            if p.vy > -145 then p.vy = -145 end
            addS[#addS + 1] = { x = b.x - 2, y = b.y, w = b.w, h = 11, vx = -155, vy = 580, life = 0.40, m5 = true, side = true, b6 = true }
            addS[#addS + 1] = { x = b.x + 2, y = b.y, w = b.w, h = 11, vx = 155, vy = 580, life = 0.40, m5 = true, side = true, b6 = true }
      elseif meta.boot == "beam" then
            table.remove(shots, i)
            p.cd = 0.22
            if p.vy > -165 then p.vy = -165 end
            fireBeam()
      end
    end
  end

  
for i = 1, #addS do
    shots[#shots + 1] = addS[i]
  end
if meta.mag > 0 and magT <= 0 then
    local px = p.x + p.w * 0.5
    local py = p.y + p.h * 0.5
    local rad = 96 + c5.pull * 75 + meta.mag * 40
    for i = 1, #drops do
        local d = drops[i]
        if (d.k == "s" or d.k == "b") and not d.pulled then
            local dx = px - (d.x + d.w * 0.5)
            local dy = py - (d.y + d.h * 0.5)
            local dist = math.sqrt(dx * dx + dy * dy)
            if dist < rad and dist > 0.1 then
                d.x = d.x + (dx / dist) * 330 * step
                d.y = d.y + (dy / dist) * 330 * step
        end
      end
    end
  end
end


local function drawBtn(r, txt, fill, border, txtCol)
local mx, my = love.mouse.getPosition()
local hov = cupid.pointInside(r, mx, my)
love.graphics.setColor(hov and { fill[1] + 0.08, fill[2] + 0.08, fill[3] + 0.08 } or fill)
love.graphics.rectangle("fill", r.x, r.y, r.w, r.h)
love.graphics.setColor(hov and { 1, 1, 1 } or border)
love.graphics.rectangle("line", r.x, r.y, r.w, r.h)
love.graphics.setColor(txtCol or { 1, 1, 1 })
love.graphics.printf(txt, r.x, r.y + math.floor(r.h * 0.5) - 7, r.w, "center")
end
local draw5 = love.draw
function love.draw()
draw5()
if c6.st == "play" then
    if #c6.beams > 0 then
        local ox, oy = 0, 0
        if shk > 0 then
            ox = (love.math.random() - 0.5) * shkM * 2
            oy = (love.math.random() - 0.5) * shkM * 2
      end
        love.graphics.setScissor(lx, 0, rx - lx, h)
        love.graphics.push()
        love.graphics.translate(ox, -camY + oy)
        for i = 1, #c6.beams do
            local bm = c6.beams[i]
            local a = bm.life / bm.max
            love.graphics.setColor(0.32, 0.90, 1, a * 0.85)
            love.graphics.rectangle("fill", bm.x, bm.y, bm.w, bm.h)
            love.graphics.setColor(1, 1, 1, a)
            love.graphics.rectangle("fill", bm.x + 3, bm.y, math.max(2, bm.w - 6), bm.h)
      end
        love.graphics.pop()
        love.graphics.setScissor()
    end
love.graphics.setColor(0.70, 0.76, 0.84)
    love.graphics.print("boot " .. meta.boot:upper(), rx + 12, h - 26)
    return
  end
if c6.st == "title" then
    love.graphics.setColor(0.05, 0.05, 0.07, 0.86)
    love.graphics.rectangle("fill", 0, 0, w, h)
local px = math.floor(w * 0.5 - 230)
    love.graphics.setColor(0.11, 0.12, 0.15)
    love.graphics.rectangle("fill", px, 72, 460, 426)
    love.graphics.setColor(0.42, 0.96, 0.82)
    love.graphics.rectangle("line", px, 72, 460, 426)
    love.graphics.rectangle("fill", px, 72, 460, 6)
love.graphics.setColor(0.86, 0.96, 0.92)
    love.graphics.printf("S U B - L E V E L", 0, 108, w, "center")
    love.graphics.setColor(0.58, 0.64, 0.72)
    love.graphics.printf("VERTICAL SHAFT DESCENT", 0, 134, w, "center")
love.graphics.setColor(0.16, 0.18, 0.22)
    love.graphics.rectangle("fill", px + 26, 170, 408, 72)
    love.graphics.setColor(0.32, 0.36, 0.44)
    love.graphics.rectangle("line", px + 26, 170, 408, 72)
love.graphics.setColor(0.92, 0.94, 0.98)
    love.graphics.printf("BEST DEPTH: " .. meta.bestD .. "m    BEST PTS: " .. meta.bestP, 0, 184, w, "center")
    love.graphics.setColor(0.35, 0.94, 0.88)
    love.graphics.printf("SHARDS: " .. meta.shd .. "    TOP CHAIN: x" .. meta.bestC .. "    RUNS: " .. meta.runs, 0, 212, w, "center")
love.graphics.setColor(0.72, 0.76, 0.82)
    love.graphics.printf("A/D OR ARROWS: MOVE   |   SPACE: JUMP + FIRE   |   R: RESET", 0, 268, w, "center")
drawBtn(btnRect(318, 224, 48), "DROP IN [ENTER]", { 0.16, 0.44, 0.40 }, { 0.42, 0.96, 0.82 }, { 1, 1, 1 })
    drawBtn(btnRect(378, 224, 42), "WORKSHOP (" .. meta.shd .. " SHD)", { 0.18, 0.20, 0.26 }, { 1, 0.86, 0.30 }, { 1, 0.90, 0.40 })
    drawBtn(btnRect(432, 224, 38), "BOOT: " .. meta.boot:upper(), { 0.14, 0.16, 0.22 }, { 0.56, 0.64, 0.76 }, { 0.88, 0.92, 0.98 })
if c6.msgT > 0 then
        love.graphics.setColor(c6.msgCol[1], c6.msgCol[2], c6.msgCol[3])
        love.graphics.printf(c6.msg, 0, 514, w, "center")
    end
  elseif c6.st == "shop" then
    love.graphics.setColor(0.05, 0.05, 0.07, 0.92)
    love.graphics.rectangle("fill", 0, 0, w, h)
drawBtn({ x = 24, y = 22, w = 112, h = 36 }, "< BACK", { 0.16, 0.18, 0.24 }, { 0.56, 0.62, 0.72 }, { 1, 1, 1 })
love.graphics.setColor(1, 0.88, 0.32)
    love.graphics.printf("WORKSHOP   |   SHARDS: " .. meta.shd, 0, 32, w, "center")
    love.graphics.setColor(0.68, 0.74, 0.82)
    love.graphics.printf("CLICK MODULE TO INSTALL OR EQUIP  (SAVES AUTO)", 0, 68, w, "center")
    love.graphics.setColor(0.42, 0.96, 0.82)
    love.graphics.printf("ACTIVE BOOT: " .. meta.boot:upper(), 0, 96, w, "center")
local mx, my = love.mouse.getPosition()
    for i = 1, #shop do
        local it = shop[i]
        local r = shopRect(i)
        local mxed = it.maxed()
        local pr = it.cost()
        local can = meta.shd >= pr
        local hov = cupid.pointInside(r, mx, my)
love.graphics.setColor(hov and { 0.20, 0.22, 0.28 } or { 0.13, 0.14, 0.18 })
        love.graphics.rectangle("fill", r.x, r.y, r.w, r.h)
local br = mxed and { 0.38, 0.94, 0.78 } or (can and { 1, 0.86, 0.30 } or { 0.32, 0.35, 0.42 })
        love.graphics.setColor(br)
        love.graphics.rectangle("line", r.x, r.y, r.w, r.h)
        love.graphics.rectangle("fill", r.x, r.y, r.w, 4)
love.graphics.setColor(1, 1, 1)
        love.graphics.printf(it.name, r.x + 6, r.y + 18, r.w - 12, "center")
        love.graphics.setColor(0.72, 0.78, 0.86)
        love.graphics.printf(it.desc, r.x + 6, r.y + 48, r.w - 12, "center")
local foot = mxed and it.tag() or (it.tag() .. " - " .. pr .. " SHD")
        if it.equip and not mxed then foot = pr .. " SHD" end
        if it.id == "aegis" and not mxed then foot = pr .. " SHD" end
        love.graphics.setColor(mxed and { 0.38, 0.94, 0.78 } or (can and { 1, 0.88, 0.34 } or { 0.54, 0.56, 0.62 }))
        love.graphics.printf(foot, r.x + 6, r.y + 88, r.w - 12, "center")
    end
if c6.msgT > 0 then
        love.graphics.setColor(c6.msgCol[1], c6.msgCol[2], c6.msgCol[3])
        love.graphics.printf(c6.msg, 0, 444, w, "center")
    end
  elseif c6.st == "over" then
    love.graphics.setColor(0.05, 0.05, 0.07, 0.90)
    love.graphics.rectangle("fill", 0, 0, w, h)
local px = math.floor(w * 0.5 - 230)
    love.graphics.setColor(0.11, 0.12, 0.15)
    love.graphics.rectangle("fill", px, 84, 460, 434)
    love.graphics.setColor(0.95, 0.30, 0.34)
    love.graphics.rectangle("line", px, 84, 460, 434)
    love.graphics.rectangle("fill", px, 84, 460, 6)
love.graphics.setColor(1, 0.36, 0.38)
    love.graphics.printf("SIGNAL LOST  -  SECTOR " .. sec, 0, 114, w, "center")
if c6.newBest then
        love.graphics.setColor(1, 0.88, 0.32)
        love.graphics.printf("NEW RECORD", 0, 140, w, "center")
    end
love.graphics.setColor(0.16, 0.18, 0.22)
    love.graphics.rectangle("fill", px + 26, 170, 408, 146)
    love.graphics.setColor(0.32, 0.36, 0.44)
    love.graphics.rectangle("line", px + 26, 170, 408, 146)
love.graphics.setColor(1, 1, 1)
    love.graphics.printf("DEPTH: " .. depth .. "m   (BEST " .. meta.bestD .. "m)", 0, 186, w, "center")
    love.graphics.printf("SCORE: " .. pts .. "   (BEST " .. meta.bestP .. ")", 0, 212, w, "center")
    love.graphics.printf("KILLS: " .. kills .. "   TOP CHAIN: x" .. maxCmb .. "   MODS: " .. c5.mods, 0, 238, w, "center")
    love.graphics.setColor(0.35, 0.94, 0.88)
    local bonTxt = (c6.bonShd > 0) and (" (+" .. c6.bonShd .. " SCAV)") or ""
    love.graphics.printf("SHARDS BANKED: +" .. c6.earned .. bonTxt .. "   TOTAL: " .. meta.shd, 0, 272, w, "center")
drawBtn(btnRect(344, 224, 46), "DROP AGAIN [R / ENTER]", { 0.16, 0.44, 0.40 }, { 0.42, 0.96, 0.82 }, { 1, 1, 1 })
    drawBtn(btnRect(402, 224, 42), "WORKSHOP (" .. meta.shd .. " SHD)", { 0.18, 0.20, 0.26 }, { 1, 0.86, 0.30 }, { 1, 0.90, 0.40 })
    drawBtn(btnRect(456, 224, 36), "TITLE SCREEN", { 0.14, 0.16, 0.22 }, { 0.50, 0.54, 0.64 }, { 0.82, 0.86, 0.92 })
  end
end



local c7 = {
paused = false,
rt = 0,
lastSec = 1,
oldBestD = 0,
oldBestP = 0,
passedD = false,
ban = "",
banT = 0,
banCol = { 0.42, 0.96, 0.82 },
dmgF = 0,
modF = 0,
lastHp = 4,
lastMods = 0
}
local function fmtTime(t)
local s = math.floor(t)
local m = math.floor(s / 60)
local r = s % 60
return string.format("%02d:%02d", m, r)
end
local function showBan(txt, col)
c7.ban = txt
c7.banT = 2.2
c7.banCol = col or { 0.42, 0.96, 0.82 }
end
local function init7()
c7.paused = false
c7.rt = 0
c7.lastSec = 1
c7.oldBestD = meta.bestD
c7.oldBestP = meta.bestP
c7.passedD = false
c7.ban = ""
c7.banT = 0
c7.dmgF = 0
c7.modF = 0
c7.lastHp = p.hp or 4
c7.lastMods = c5.mods or 0
p.c7 = true
end

local function pauseBtnRect()
return { x = rx + 10, y = h - 38, w = math.max(84, wallW - 20), h = 26 }
end
local load6 = love.load
function love.load()
load6()
cupid.input.bind("pause", { "escape", "p", "pad:start" })
init7()
end

local rs6 = love.resize
function love.resize(nw, nh)
local oldLx = lx
if rs6 then rs6(nw, nh) end
w, h = nw, nh
wallW = math.max(114, math.floor((w - 560) * 0.5))
if w - wallW * 2 < 360 then
wallW = math.max(96, math.floor((w - 360) * 0.5))
  end
lx = wallW
rx = w - wallW
local dlx = lx - oldLx
if dlx ~= 0 then
if p.x then
p.x = math.max(lx, math.min(rx - p.w, p.x + dlx))
    end
for i = 1, #plat do
plat[i].x = plat[i].x + dlx
if plat[i].minX then plat[i].minX = plat[i].minX + dlx end
if plat[i].maxX then plat[i].maxX = plat[i].maxX + dlx end
    end
for i = 1, #deco do deco[i].x = deco[i].x + dlx end
for i = 1, #foes do
foes[i].x = foes[i].x + dlx
if foes[i].minX then foes[i].minX = foes[i].minX + dlx end
if foes[i].maxX then foes[i].maxX = foes[i].maxX + dlx end
    end
for i = 1, #shots do shots[i].x = shots[i].x + dlx end
for i = 1, #eb do eb[i].x = eb[i].x + dlx end
for i = 1, #drops do drops[i].x = drops[i].x + dlx end
for i = 1, #pops do pops[i].x = pops[i].x + dlx end
for i = 1, #bits do bits[i].x = bits[i].x + dlx end
for i = 1, #tr do tr[i].x = tr[i].x + dlx end
for i = 1, #gates do
if gates[i].gx then gates[i].gx = gates[i].gx + dlx end
    end
for i = 1, #waves do waves[i].cx = waves[i].cx + dlx end
for i = 1, #c6.beams do c6.beams[i].x = c6.beams[i].x + dlx end
  end
end


local mp6 = love.mousepressed
function love.mousepressed(x, y, btn)
if btn ~= 1 then return end
if c6.st == "play" and c7.paused then
    if cupid.pointInside(btnRect(298, 224, 44), x, y) then
        c7.paused = false
    elseif cupid.pointInside(btnRect(354, 224, 40), x, y) then
        c7.paused = false
        startRun()
        init7()
    elseif cupid.pointInside(btnRect(406, 224, 38), x, y) then
        c7.paused = false
        c6.st = "title"
    end
    return
  end
  
if c6.st == "play" and not c5.open and not dead then
    if cupid.pointInside(pauseBtnRect(), x, y) then
        c7.paused = true
        return
    end
  end
  
if mp6 then mp6(x, y, btn) end
end
local upd6 = love.update
function love.update(dt)
if c6.st ~= "play" then
c7.paused = false
upd6(dt)
return
  end
  
if not p.c7 then init7() end
if c7.paused then
    cupid.update(dt)
    if cupid.input.pressed("pause") or cupid.input.pressed("go") then
        c7.paused = false
    elseif cupid.input.pressed("reset") then
        c7.paused = false
        startRun()
        init7()
    end
    return
  end

  
upd6(dt)
if c6.st ~= "play" then return end
if not p.c7 then
    init7()
    return
  end
local step = math.min(dt, 0.025)
if c7.banT > 0 then c7.banT = math.max(0, c7.banT - step) end
if c7.dmgF > 0 then c7.dmgF = math.max(0, c7.dmgF - step) end
if c7.modF > 0 then c7.modF = math.max(0, c7.modF - step) end
if c5.open or dead then return end
if cupid.input.pressed("pause") then
    c7.paused = true
    return
  end
  
c7.rt = c7.rt + step
if (p.hp or 4) < c7.lastHp then
    c7.dmgF = 0.28
  end
c7.lastHp = p.hp or 4
if (c5.mods or 0) > c7.lastMods then
    c7.modF = 0.24
  end
c7.lastMods = c5.mods or 0
if sec > c7.lastSec then
    c7.lastSec = sec
    showBan("SECTOR " .. sec .. "  -  DEPTH THREAT UP", trimCols[((sec - 1) % #trimCols) + 1])
  end
if not c7.passedD and c7.oldBestD >= 50 and depth > c7.oldBestD then
    c7.passedD = true
    showBan("NEW DEPTH RECORD!", { 1, 0.88, 0.32 })
    addShk(0.10, 3)
  end
end


local function drawPips(x, y, uw, cur, tot, cols, colOn, colOff, ph)
local gap = 3
local pw = math.floor((uw - (cols - 1) * gap) / cols)
for i = 1, tot do
local r = math.floor((i - 1) / cols)
local c = (i - 1) % cols
local px = x + c * (pw + gap)
local py = y + r * (ph + gap)
love.graphics.setColor(i <= cur and colOn or colOff)
love.graphics.rectangle("fill", px, py, pw, ph)
love.graphics.setColor(0.08, 0.08, 0.10)
love.graphics.rectangle("line", px, py, pw, ph)
  end
local rows = math.max(1, math.ceil(tot / cols))
return y + rows * (ph + gap)
end
local draw6 = love.draw
function love.draw()
draw6()
if c6.st == "over" then
    love.graphics.setColor(0.74, 0.80, 0.88)
    love.graphics.printf("RUN TIME: " .. fmtTime(c7.rt) .. "   BOOT: " .. meta.boot:upper(), 0, 294, w, "center")
    return
  end
if c6.st ~= "play" then return end
if not c5.open and not dead then
    local tc = trimCols[((sec - 1) % #trimCols) + 1]
love.graphics.setScissor(lx, 0, rx - lx, h)
if c7.oldBestD >= 50 then
        local by = (c7.oldBestD * 10 + 180) - camY
        if by > -20 and by < h + 20 then
            love.graphics.setColor(1, 0.88, 0.32, 0.72)
            for dx = lx + 8, rx - 20, 18 do
                love.graphics.rectangle("fill", dx, by, 10, 2)
        end
            love.graphics.setColor(0.10, 0.10, 0.13, 0.9)
            love.graphics.rectangle("fill", rx - 88, by - 16, 82, 16)
            love.graphics.setColor(1, 0.88, 0.32)
            love.graphics.rectangle("line", rx - 88, by - 16, 82, 16)
            love.graphics.print("BEST " .. c7.oldBestD .. "m", rx - 82, by - 15)
      end
    end

    
if (p.hp or 4) == 1 then
        local a = 0.22 + math.abs(math.sin(love.timer.getTime() * 8)) * 0.32
        love.graphics.setColor(1, 0.22, 0.26, a)
        love.graphics.rectangle("fill", lx, 0, 6, h)
        love.graphics.rectangle("fill", rx - 6, 0, 6, h)
    end
if c7.dmgF > 0 then
        love.graphics.setColor(0.95, 0.18, 0.22, c7.dmgF * 1.1)
        love.graphics.rectangle("fill", lx, 0, rx - lx, h)
    end
if c7.modF > 0 then
        love.graphics.setColor(0.38, 0.96, 0.82, c7.modF * 0.9)
        love.graphics.rectangle("fill", lx, 0, rx - lx, h)
    end
    
if c7.banT > 0 then
        local a = math.min(1, c7.banT * 1.6)
        local bw = math.min(340, rx - lx - 24)
        local bx = math.floor(lx + (rx - lx - bw) * 0.5)
        love.graphics.setColor(0.08, 0.09, 0.12, 0.90 * a)
        love.graphics.rectangle("fill", bx, 18, bw, 30)
        love.graphics.setColor(c7.banCol[1], c7.banCol[2], c7.banCol[3], a)
        love.graphics.rectangle("line", bx, 18, bw, 30)
        love.graphics.rectangle("fill", bx, 18, bw, 3)
        love.graphics.printf(c7.ban, bx, 26, bw, "center")
    end
    
love.graphics.setScissor()
love.graphics.setColor(0.11, 0.11, 0.14)
    love.graphics.rectangle("fill", 0, 0, lx - 3, h)
    love.graphics.rectangle("fill", rx + 3, 0, w - (rx + 3), h)
    love.graphics.setColor(tc[1], tc[2], tc[3])
    love.graphics.rectangle("fill", lx - 3, 0, 3, h)
    love.graphics.rectangle("fill", rx, 0, 3, h)
local firstMark = math.max(1000, math.floor(camY / 1000) * 1000)
    for my = firstMark, camY + h + 1000, 1000 do
        local sy = my - camY
        if sy > 8 and sy < h - 8 then
            love.graphics.setColor(tc[1], tc[2], tc[3], 0.85)
            love.graphics.rectangle("fill", lx - 10, sy, 7, 2)
      end
    end

    
local lx0 = 10
    local luw = lx - 22
love.graphics.setColor(0.16, 0.17, 0.21)
    love.graphics.rectangle("fill", lx0, 10, luw, 26)
    love.graphics.setColor(tc[1], tc[2], tc[3])
    love.graphics.rectangle("fill", lx0, 10, luw, 3)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("SECTOR " .. sec, lx0, 17, luw, "center")
love.graphics.setColor(0.62, 0.68, 0.76)
    love.graphics.print("DEPTH", lx0, 44)
    love.graphics.setColor(c7.passedD and { 1, 0.88, 0.32 } or { 1, 1, 1 })
    love.graphics.print(depth .. "m", lx0, 60)
local rem = math.max(0, c5.nextLock - depth)
    local lPct = math.max(0, math.min(1, (350 - rem) / 350))
    love.graphics.setColor(0.18, 0.20, 0.25)
    love.graphics.rectangle("fill", lx0, 80, luw, 8)
    love.graphics.setColor(0.38, 0.94, 0.80)
    love.graphics.rectangle("fill", lx0, 80, math.floor(luw * lPct), 8)
    love.graphics.setColor(0.66, 0.72, 0.80)
    love.graphics.print("LOCK " .. rem .. "m", lx0, 92)
local yCur = 118
    local hpLow = (p.hp or 4) == 1 and math.floor(love.timer.getTime() * 10) % 2 == 0
    love.graphics.setColor(hpLow and { 1, 0.30, 0.34 } or { 0.84, 0.86, 0.90 })
    love.graphics.print("HULL " .. (p.hp or 4) .. "/" .. (p.maxHp or 4), lx0, yCur)
    yCur = drawPips(lx0, yCur + 16, luw, p.hp or 4, p.maxHp or 4, 4, { 0.96, 0.28, 0.36 }, { 0.22, 0.22, 0.27 }, 11) + 8
if (c5.maxShld or 0) > 0 then
        love.graphics.setColor(0.35, 0.90, 1)
        love.graphics.print("AEGIS " .. c5.shld .. "/" .. c5.maxShld, lx0, yCur)
        yCur = drawPips(lx0, yCur + 16, luw, c5.shld, c5.maxShld, 4, { 0.32, 0.88, 1 }, { 0.18, 0.24, 0.30 }, 9) + 8
    end
local ov = ovT > 0
    love.graphics.setColor(ov and { 1, 0.90, 0.30 } or { 0.84, 0.86, 0.90 })
    love.graphics.print("CELL " .. p.ammo .. "/" .. p.maxAmmo, lx0, yCur)
    local cCol = ov and { 1, 0.92, 0.32 } or { 1, 0.80, 0.28 }
    yCur = drawPips(lx0, yCur + 16, luw, p.ammo, p.maxAmmo, 4, cCol, { 0.22, 0.22, 0.26 }, 9) + 10
local sy0 = math.max(yCur + 4, h - 94)
    love.graphics.setColor(0.15, 0.16, 0.20)
    love.graphics.rectangle("fill", lx0, sy0, luw, 82)
    love.graphics.setColor(0.28, 0.31, 0.38)
    love.graphics.rectangle("line", lx0, sy0, luw, 82)
    love.graphics.setColor(0.76, 0.82, 0.90)
    love.graphics.print("TIME " .. fmtTime(c7.rt), lx0 + 6, sy0 + 8)
    love.graphics.print("KILL " .. kills, lx0 + 6, sy0 + 28)
    love.graphics.print("CRAT " .. broken, lx0 + 6, sy0 + 46)
    love.graphics.setColor(0.42, 0.96, 0.82)
    love.graphics.print("MODS " .. (c5.mods or 0), lx0 + 6, sy0 + 64)
local rx0 = rx + 10
    local ruw = math.max(84, wallW - 20)
love.graphics.setColor(0.62, 0.68, 0.76)
    love.graphics.print("SCORE", rx0, 12)
    local beatP = c7.oldBestP > 0 and pts > c7.oldBestP
    love.graphics.setColor(beatP and { 1, 0.88, 0.32 } or { 1, 1, 1 })
    love.graphics.print(tostring(pts), rx0, 28)
    love.graphics.setColor(0.48, 0.52, 0.60)
    love.graphics.print("BEST " .. math.max(meta.bestP, pts), rx0, 46)
love.graphics.setColor(0.62, 0.68, 0.76)
    love.graphics.print("SHARDS", rx0, 74)
    love.graphics.setColor(0.32, 0.94, 0.88)
    love.graphics.print("+" .. shd, rx0, 90)
    love.graphics.setColor(0.48, 0.52, 0.60)
    love.graphics.print("BANK " .. meta.shd, rx0, 108)
love.graphics.setColor(0.15, 0.16, 0.20)
    love.graphics.rectangle("fill", rx0, 134, ruw, 56)
    local cBr = (cmb >= 8) and { 0.35, 0.96, 0.62 } or ((cmb >= 5) and { 1, 0.86, 0.28 } or ((cmb >= 3) and { 0.36, 0.92, 0.86 } or { 0.30, 0.33, 0.40 }))
    love.graphics.setColor(cBr)
    love.graphics.rectangle("line", rx0, 134, ruw, 56)
    love.graphics.print("CHAIN x" .. cmb, rx0 + 6, 141)
    local nxt = (cmb < 3) and 3 or ((cmb < 5) and 5 or 8)
    local cPct = math.min(1, cmb / nxt)
    love.graphics.setColor(0.22, 0.24, 0.30)
    love.graphics.rectangle("fill", rx0 + 6, 162, ruw - 12, 8)
    love.graphics.setColor(cBr)
    love.graphics.rectangle("fill", rx0 + 6, 162, math.floor((ruw - 12) * cPct), 8)
    love.graphics.setColor(0.62, 0.68, 0.76)
    love.graphics.print("TOP x" .. maxCmb, rx0 + 6, 173)
local by = 204
    if ovT > 0 then
        love.graphics.setColor(1, 0.90, 0.28)
        love.graphics.print("OVERDRIVE", rx0, by)
        love.graphics.setColor(0.20, 0.20, 0.25)
        love.graphics.rectangle("fill", rx0, by + 16, ruw, 8)
        love.graphics.setColor(1, 0.90, 0.28)
        love.graphics.rectangle("fill", rx0, by + 16, math.floor(ruw * (ovT / 4.5)), 8)
        by = by + 34
    end
    
    if magT > 0 then
        love.graphics.setColor(0.32, 0.86, 1)
        love.graphics.print("MAGNET", rx0, by)
        love.graphics.setColor(0.20, 0.20, 0.25)
        love.graphics.rectangle("fill", rx0, by + 16, ruw, 8)
        love.graphics.setColor(0.32, 0.86, 1)
        love.graphics.rectangle("fill", rx0, by + 16, math.floor(ruw * (magT / 6.0)), 8)
    end

    
local bCol = (meta.boot == "beam") and { 0.32, 0.90, 1 } or ((meta.boot == "spread") and { 1, 0.66, 0.26 } or { 0.78, 0.92, 0.85 })
    love.graphics.setColor(0.15, 0.16, 0.20)
    love.graphics.rectangle("fill", rx0, h - 94, ruw, 46)
    love.graphics.setColor(bCol)
    love.graphics.rectangle("line", rx0, h - 94, ruw, 46)
    love.graphics.rectangle("fill", rx0, h - 94, ruw, 3)
    love.graphics.setColor(0.64, 0.70, 0.78)
    love.graphics.print("BOOT", rx0 + 6, h - 86)
    love.graphics.setColor(bCol)
    love.graphics.print(meta.boot:upper(), rx0 + 6, h - 68)
drawBtn(pauseBtnRect(), "[P] PAUSE", { 0.16, 0.18, 0.24 }, { 0.48, 0.54, 0.64 }, { 0.90, 0.92, 0.96 })
  end
  
if c7.paused then
    love.graphics.setColor(0.04, 0.04, 0.06, 0.82)
    love.graphics.rectangle("fill", 0, 0, w, h)
local px = math.floor(w * 0.5 - 190)
    love.graphics.setColor(0.11, 0.12, 0.15)
    love.graphics.rectangle("fill", px, 132, 380, 336)
    love.graphics.setColor(0.42, 0.96, 0.82)
    love.graphics.rectangle("line", px, 132, 380, 336)
    love.graphics.rectangle("fill", px, 132, 380, 6)
love.graphics.setColor(1, 1, 1)
    love.graphics.printf("PAUSED", 0, 158, w, "center")
love.graphics.setColor(0.16, 0.18, 0.22)
    love.graphics.rectangle("fill", px + 24, 192, 332, 86)
    love.graphics.setColor(0.32, 0.36, 0.44)
    love.graphics.rectangle("line", px + 24, 192, 332, 86)
love.graphics.setColor(0.90, 0.92, 0.96)
    love.graphics.printf("DEPTH: " .. depth .. "m   SECTOR: " .. sec .. "   TIME: " .. fmtTime(c7.rt), 0, 206, w, "center")
    love.graphics.printf("SCORE: " .. pts .. "   SHARDS: +" .. shd, 0, 230, w, "center")
    love.graphics.setColor(0.42, 0.96, 0.82)
    love.graphics.printf("BOOT: " .. meta.boot:upper() .. "   MODS: " .. (c5.mods or 0), 0, 254, w, "center")
drawBtn(btnRect(298, 224, 44), "RESUME [ESC / P]", { 0.16, 0.44, 0.40 }, { 0.42, 0.96, 0.82 }, { 1, 1, 1 })
    drawBtn(btnRect(354, 224, 40), "RESTART RUN [R]", { 0.18, 0.20, 0.26 }, { 1, 0.86, 0.30 }, { 1, 0.90, 0.40 })
    drawBtn(btnRect(406, 224, 38), "EXIT TO TITLE", { 0.14, 0.16, 0.22 }, { 0.50, 0.54, 0.64 }, { 0.82, 0.86, 0.92 })
  end
end


local spr = {}
local snd = {}
local bgm = nil
local c8 = {
mute = false,
dir = 1,
hasSpr = false
}
local function loadImg(name)
local paths = { "sprites/" .. name .. ".png", name .. ".png" }
for i = 1, #paths do
local ok, img = pcall(love.graphics.newImage, paths[i])
if ok and img then
img:setFilter("nearest", "nearest")
c8.hasSpr = true
return img
    end
  end
return nil
end


local function loadSnd(name)
local paths = {
"sfx/" .. name .. ".wav",
name .. ".wav",
"sfx/" .. name .. ".ogg",
name .. ".ogg"
  }
for i = 1, #paths do
local ok, src = pcall(love.audio.newSource, paths[i], "static")
if ok and src then return src end
  end
return nil
end
local function loadBgm()
local paths = {
"sfx/bgm.wav",
"sfx/bgm.ogg",
"bgm.wav",
"bgm.ogg",
"music.wav",
"music.ogg"
  }
for i = 1, #paths do
local ok, src = pcall(love.audio.newSource, paths[i], "static")
if ok and src then
src:setLooping(true)
src:setVolume(0.35)
return src
    end
  end
return nil
end


local function sfx(k, pit, vol)
if c8.mute then return end
if k == "boom" and not snd.boom then
k = "hit"
pit = (pit or 1) * 0.55
  elseif k == "jump" and not snd.jump then
k = "stomp"
pit = (pit or 1) * 1.25
  elseif k == "click" and not snd.click then
k = "pickup"
pit = (pit or 1) * 1.3
  end
local src = snd[k]
if not src then return end
pcall(function()
local c = src:clone()
if pit then c:setPitch(pit) end
if vol then c:setVolume(vol) end
c:play()
    end)
end


local function setMute(v)
c8.mute = v
cupid.save("sub_mute", c8.mute)
if bgm then
pcall(function()
if c8.mute then
bgm:pause()
        else
bgm:play()
        end
      end)
  end
end


local function muteBtnRect()
if c6.st == "play" and not c7.paused and not c5.open and not dead then
return { x = rx + 10, y = h - 128, w = math.max(84, wallW - 20), h = 26 }
  end
return { x = w - 118, y = 18, w = 102, h = 28 }
end
local function init8()
c8.dir = 1
p.c8 = true
end


local load7 = love.load
function love.load()
load7()
cupid.input.bind("mute", { "m" })
c8.mute = cupid.load("sub_mute", false) == true
spr.player = loadImg("player")
spr.d = loadImg("drone")
spr.n = loadImg("mine")
spr.t = loadImg("turret")
spr.k = loadImg("crawler")
spr.c = loadImg("crate")
spr.h = loadImg("heavy")
spr.e = loadImg("barrel")
spr.s = loadImg("shard")
spr.b = loadImg("bigshard")
spr.dh = loadImg("medkit")
spr.dc = loadImg("cell")
spr.dm = loadImg("magnet")
snd.shoot = loadSnd("shoot")
snd.stomp = loadSnd("stomp")
snd.hit = loadSnd("hit")
snd.pickup = loadSnd("pickup")
snd.hurt = loadSnd("hurt")
snd.airlock = loadSnd("airlock")
snd.boom = loadSnd("boom")
snd.jump = loadSnd("jump")
snd.click = loadSnd("click")
bgm = loadBgm()
if bgm and not c8.mute then
    pcall(function() bgm:play() end)
  end
init8()
end

local mp7 = love.mousepressed
function love.mousepressed(x, y, btn)
if btn == 1 and cupid.pointInside(muteBtnRect(), x, y) then
setMute(not c8.mute)
if not c8.mute then sfx("click", 1.1, 0.5) end
return
  end
local pSt = c6.st
local pShd = meta.shd
local pBoot = meta.boot
local pMods = c5.mods or 0
local pPause = c7.paused
if mp7 then mp7(x, y, btn) end
if meta.shd < pShd or (c5.mods or 0) > pMods then
    sfx("airlock", 1.1, 0.75)
  elseif c6.st ~= pSt or meta.boot ~= pBoot or c7.paused ~= pPause then
    sfx("click", 1.0, 0.55)
  end
end


local upd7 = love.update
function love.update(dt)
local pSt = c6.st
local pOpen = c5.open
local pGrd = p.ground
local pShots = #shots
local pBeams = #c6.beams
local pKills = kills
local pBrk = broken
local pBoom = booms
local pHp = p.hp or 4
local pShld = c5.shld or 0
local pShd = shd
local pOv = ovT
local pMag = magT
local pMods = c5.mods or 0
local pSec = sec
local pPass = c7.passedD
upd7(dt)

  
if cupid.input.pressed("mute") then
    setMute(not c8.mute)
  end
if c6.st == "over" and pSt ~= "over" then
    sfx("hurt", 0.55, 0.85)
  end
if c6.st ~= "play" then return end
if not p.c8 then
    init8()
    return
  end
if p.vx and p.vx > 5 then
    c8.dir = 1
  elseif p.vx and p.vx < -5 then
    c8.dir = -1
  end
  
if c7.paused then return end
if c5.open and not pOpen then
    sfx("airlock", 1.0, 0.8)
  end
if (c5.mods or 0) > pMods then
    sfx("airlock", 1.25, 0.8)
  end
  
if c5.open or dead then return end
if #c6.beams > pBeams then
    sfx("shoot", 0.65, 0.85)
  elseif #shots > pShots then
    local pit = (meta.boot == "spread") and 0.82 or (0.95 + love.math.random() * 0.14)
    sfx("shoot", pit, 0.65)
  end
  
if pGrd and not p.ground and p.vy < -250 then
    sfx("jump", 1.0, 0.65)
  end
if booms > pBoom then
    sfx("boom", 0.9 + love.math.random() * 0.15, 0.9)
  end
  
local fHit = false
for i = 1, #foes do
    local f = foes[i]
    if f.fl and f.fl > 0.05 and not f.s8 then
        f.s8 = true
        fHit = true
    elseif not f.fl or f.fl <= 0.01 then
        f.s8 = false
    end
  end

  
if kills > pKills and p.vy == -345 then
    sfx("stomp", 0.95 + math.min(0.4, cmb * 0.05), 0.85)
  elseif kills > pKills then
    sfx("hit", 0.85 + love.math.random() * 0.2, 0.75)
  elseif broken > pBrk or fHit then
    sfx("hit", 1.05 + love.math.random() * 0.2, 0.6)
  end
if (p.hp or 4) < pHp then
    sfx("hurt", 0.9, 0.9)
  elseif (c5.shld or 0) < pShld then
    sfx("hurt", 1.45, 0.75)
  end
if ovT > pOv or magT > pMag or (p.hp or 4) > pHp then
    sfx("pickup", 1.2, 0.8)
  elseif shd > pShd then
    sfx("pickup", 0.92 + math.min(0.45, cmb * 0.05), 0.6)
  end
if sec > pSec or (c7.passedD and not pPass) then
    sfx("airlock", 1.15, 0.75)
  end
end


local function drawSprBox(img, cx, cy, dw, dh, flip, col)
local iw, ih = img:getDimensions()
love.graphics.setColor(col or { 1, 1, 1 })
love.graphics.draw(img, cx, cy, 0, (flip or 1) * (dw / iw), dh / ih, iw * 0.5, ih * 0.5)
end
local draw7 = love.draw
function love.draw()
draw7()
if c8.hasSpr and c6.st == "play" and not c5.open and not dead and not c7.paused then
    local ox, oy = 0, 0
    if shk > 0 then
        ox = (love.math.random() - 0.5) * shkM * 2
        oy = (love.math.random() - 0.5) * shkM * 2
    end
love.graphics.setScissor(lx, 0, rx - lx, h)
    love.graphics.push()
    love.graphics.translate(ox, -camY + oy)
for i = 1, #plat do
        local pl = plat[i]
        local img = spr[pl.k]
        if img then
            love.graphics.setColor(0.08, 0.08, 0.10)
            love.graphics.rectangle("fill", pl.x - 1, pl.y - 1, pl.w + 2, pl.h + 2)
            local col = (pl.fl > 0) and { 1, 0.55, 0.55 } or { 1, 1, 1 }
            drawSprBox(img, pl.x + pl.w * 0.5, pl.y + pl.h * 0.5, pl.w, pl.h, 1, col)
            if pl.k == "h" and pl.hp == 1 then
                love.graphics.setColor(0.10, 0.08, 0.08, 0.72)
                love.graphics.rectangle("fill", pl.x + 12, pl.y + 12, pl.w - 24, pl.h - 24)
        end
      end
    end
    
for i = 1, #drops do
        local d = drops[i]
        local dk = (d.k == "s" or d.k == "b") and d.k or ("d" .. d.k)
        local img = spr[dk]
        if img then
            love.graphics.setColor(0.08, 0.08, 0.10)
            love.graphics.rectangle("fill", d.x - 1, d.y - 1, d.w + 2, d.h + 2)
            local sz = math.max(16, d.w + 4)
            drawSprBox(img, d.x + d.w * 0.5, d.y + d.h * 0.5, sz, sz, 1)
      end
    end
    
for i = 1, #foes do
        local f = foes[i]
        local img = spr[f.k]
        if img then
            love.graphics.setColor(0.08, 0.08, 0.10)
            love.graphics.rectangle("fill", f.x - 1, f.y - 1, f.w + 2, f.h + 2)
            local flip = 1
            if f.k == "d" or f.k == "k" then
                flip = (f.vx < 0) and -1 or 1
        elseif f.k == "t" then
                flip = (f.dir == -1) and -1 or 1
        end
            local sz = math.max(f.w, f.h) + 4
            local col = (f.fl > 0) and { 1, 0.35, 0.35 } or { 1, 1, 1 }
            drawSprBox(img, f.x + f.w * 0.5, f.y + f.h * 0.5, sz, sz, flip, col)
      end
    end
    
if spr.player then
        love.graphics.setColor(0.08, 0.08, 0.10)
        love.graphics.rectangle("fill", p.x - 1, p.y - 1, p.w + 2, p.h + 2)
        local blink = (p.inv or 0) > 0 and math.floor(love.timer.getTime() * 18) % 2 == 0
        local col = blink and { 1, 0.30, 0.34, 0.72 } or ((ovT > 0) and { 1, 0.94, 0.52 } or { 1, 1, 1 })
        drawSprBox(spr.player, p.x + p.w * 0.5, p.y + p.h * 0.5, 30, 30, c8.dir, col)
        if ovT > 0 then
            love.graphics.setColor(1, 0.90, 0.28)
            love.graphics.rectangle("line", p.x - 2, p.y - 2, p.w + 4, p.h + 4)
      end
        if c5.shld > 0 then
            love.graphics.setColor(0.32, 0.88, 1)
            love.graphics.rectangle("line", p.x - 4, p.y - 4, p.w + 8, p.h + 8)
      end
    end

    
for i = 1, #pops do
        local pp = pops[i]
        love.graphics.setColor(pp.col[1], pp.col[2], pp.col[3], pp.t / pp.max)
        love.graphics.print(pp.txt, pp.x, pp.y)
    end
    
love.graphics.pop()
    love.graphics.setScissor()
  end
  
if c8.hasSpr and c6.st == "title" then
    local px = math.floor(w * 0.5 - 230)
    if spr.player then
        drawSprBox(spr.player, px + 54, 118, 32, 32, 1)
    end
    if spr.d then
        drawSprBox(spr.d, px + 406, 118, 32, 32, -1)
    end
  end


local mr = muteBtnRect()
local lbl = c8.mute and "[M] SFX OFF" or "[M] SFX ON"
local bdr = c8.mute and { 0.88, 0.32, 0.34 } or { 0.42, 0.96, 0.82 }
local tcol = c8.mute and { 0.95, 0.55, 0.55 } or { 0.88, 0.94, 0.92 }
drawBtn(mr, lbl, { 0.14, 0.16, 0.20 }, bdr, tcol)
end

  



