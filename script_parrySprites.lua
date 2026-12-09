-- =========================================================
-- PARRY SPRITES FACE THE ENEMY (option parrySprites)
-- Soldier sprites face down the image (backpack at the top, hands at the
-- bottom) and the game turns them with soldier.rotation. Six of the game's
-- parry frames are drawn the other way round: the man parries with his back
-- to the attacker. Checked by eye against the other nine parry frames and the
-- fire / attack frames (2026-12-08; Modular Soldiers' script_poses.lua turns
-- the same frames for its own rig).
-- With the option on, the frames are turned 180 degrees. The images are made
-- once, from the game's own files, and swapped in and out live, so the option
-- can be changed mid-battle. A frame another mod has replaced is left alone.
-- =========================================================
local HF = happiFixes

local TAGS = { "ss", "officer", "luft", "jager", "vg", "volks" }

local frames -- name -> { game = image, turned = image }; built on first use

local function turnedCopy(path, original)
    local src = love.image.newImageData(path)
    local w, h = src:getDimensions()
    local dst = love.image.newImageData(w, h)
    dst:mapPixel(function(x, y) return src:getPixel(w - 1 - x, h - 1 - y) end)
    local img = love.graphics.newImage(dst)
    img:setFilter(original:getFilter())
    return img
end

-- The game loads its sprites in love.load, after our files run: build on the
-- first battle frame instead.
local function build()
    frames = {}
    for _, tag in ipairs(TAGS) do
        local name = tag .. "_parry"
        local game = rawget(_G, name)
        if type(game) == "userdata" then
            local ok, turned = pcall(turnedCopy, "sprites/" .. name .. ".png", game)
            if ok then
                frames[name] = { game = game, turned = turned }
            else
                HF.debugLog("parry sprite %s not turned: %s", name, tostring(turned))
            end
        end
    end
end

local function apply()
    if not frames then build() end
    local on = HF.on("parrySprites")
    for name, f in pairs(frames) do
        local now = rawget(_G, name)
        if now == f.game or now == f.turned then
            _G[name] = on and f.turned or f.game
        end
    end
end

local happiFixesVanillaInfantryUpdate = infantryUpdate
function infantryUpdate(...)
    apply()
    return happiFixesVanillaInfantryUpdate(...)
end
