-- =========================================================
-- tntLeftovers: the attackers' dynamite is gone once it has blown up (Classic)
-- An engineer of theirs sets a charge with placeTnt2 (urb_engine.lua ~43964), which lies there as the deco "tnt2". Ten seconds
-- later tntDetonate blows it up and then clears away the nearest deco called "tnt": the player's kind. So theirs stayed on the
-- ground for the rest of the battle, as if it had never gone off (HappiCroco, 2026-12-26: 25 of them by wave 175), and with a
-- charge of your own ticking somewhere it was that one's picture that went.
-- Here the charge that goes off is the one cleared away. Those left over from before, in a battle loaded from a save, go too: a
-- "tnt2" that no tntDetonate is waiting for.
-- =========================================================
local HF = happiFixes

local function at(d, x, y)
    return d.name == "tnt2" and type(d.x) == "number" and type(d.y) == "number" and math.abs(d.x - x) < 1 and math.abs(d.y - y) < 1
end

local vanillaDetonate = tntDetonate
if type(vanillaDetonate) == "function" then
    function tntDetonate(x, y, ...)
        if HF.on("tntLeftovers") and type(x) == "number" and type(y) == "number" then
            for _, d in ipairs(player.deco or {}) do
                if at(d, x, y) then
                    d.name = "tnt" -- (right where it goes off, so it is the nearest one the game finds)
                    break
                end
            end
        end
        return vanillaDetonate(x, y, ...)
    end
end

-- how many it cleared
function HF.clearSpentTnt()
    local cleared = 0
    for i = #player.deco, 1, -1 do
        local d = player.deco[i]
        if type(d) == "table" and d.name == "tnt2" then
            local ticking = false
            for _, a in ipairs(player.delayedAction or {}) do
                if a.action == "tntDetonate" and at(d, tonumber(a.arg1) or 1e9, tonumber(a.arg2) or 1e9) then ticking = true break end
            end
            if not ticking then
                table.remove(player.deco, i)
                cleared = cleared + 1
            end
        end
    end
    if cleared > 0 then HF.debugLog("%d spent charges cleared away", cleared) end
    return cleared
end

-- once for every battle that begins or is loaded. Not on a co-op teammate's window: what waits to go off is only known to the host
local seen
local vanillaUpdate = love.update
function love.update(dt, ...)
    local results = { vanillaUpdate(dt, ...) }
    if type(player) == "table" and type(player.deco) == "table" and player.deco ~= seen then
        seen = player.deco
        local coop = rawget(_G, "mnbCoop")
        local viewing = type(coop) == "table" and type(coop.battle) == "table" and coop.battle.viewing
        if not viewing and HF.on("tntLeftovers") then HF.clearSpentTnt() end
    end
    return unpack(results)
end

return HF
