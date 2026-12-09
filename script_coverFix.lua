-- =========================================================
-- COVER FIX (option coverFix)
-- Vanilla savedByCover() rolls only against the FIRST cover a soldier stands
-- in, even if a better one overlaps it. With the fix on, every cover is
-- checked with vanilla's own rules and the soldier rolls once against the
-- best one. happiTweaks' cover indicator asks happiFixes.on("coverFix") to
-- show the same cover the roll uses.
-- (From happiTweaks' script_coverExpanded.lua, moved 2026-12-08.)
-- =========================================================
local HF = happiFixes

local function inCircle(dude, g)
    return g.radius ~= 0 and distanceCheck2(dude, g) < g.radius
end

local function inSquare(dude, g)
    return g.width ~= 0 and dude.x > g.x and dude.x < g.x + g.width
        and dude.y > g.y and dude.y < g.y + g.length
end

-- Save chance (percent) one piece of cover gives against `shooter`, following
-- vanilla savedByCover(): circles add the ammoBonus and ignore snipers, side
-- (midpoint) cover only counts from the right side and ignores snipers,
-- directionless squares use plain cover - penetration.
local function saveChance(dude, shooter, g, ammoBonus)
    if g.cover <= 0 then return nil end
    if g.radius ~= 0 then
        if not inCircle(dude, g) or shooter.spec == "sniper" then return nil end
        return g.cover - (shooter.penetration + ammoBonus)
    elseif inSquare(dude, g) then
        if g.midpoint ~= 0 then
            if shooter.spec == "sniper" or not oppositeOfCover(dude, shooter, g) then return nil end
        end
        return g.cover - shooter.penetration
    end
    return nil
end

local function playCoverSave(dude)
    local sfx = _G["coverSave" .. randNbr(5)]:clone()
    sfx:setVolume(stepScale(dude))
    sfx:play()
end

local vanillaSavedByCover = savedByCover
function savedByCover(dude, shooter)
    if not HF.on("coverFix") then
        return vanillaSavedByCover(dude, shooter)
    end

    local ammoBonus = (shooter.ammoType == 11) and 10 or 0
    local best, bestCover = nil, nil
    for u = 1, #player.groundType do
        local g = player.groundType[u]
        local chance = saveChance(dude, shooter, g, ammoBonus)
        if chance and (not best or chance > best) then
            best, bestCover = chance, g
        end
    end
    if not best then return false end

    if randNbr(100) < best then
        playCoverSave(dude)
        -- vanilla: a Boys rifle hit on side cover wrecks it
        if bestCover.midpoint ~= 0 and bestCover.radius == 0 and shooter.weapon ~= nil
            and shooter.weapon.tag == "boysRifle" then
            destruction(bestCover.x, bestCover.y, 50)
        end
        HF.debugLog("%s saved by cover (%d%%)", tostring(dude.name), best)
        return true
    end
    return false
end
