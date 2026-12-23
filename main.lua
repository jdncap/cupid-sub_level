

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












  



