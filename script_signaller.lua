-- =========================================================
-- BEST SIGNALLER CALLS (option betterSiggy)
-- Vanilla findValidSiggy() hands a radio call to the LAST free signaller in
-- the troop list, so a fresh recruit makes the call while a veteran stands
-- by (a call succeeds on randNbr(100) < xp). With the fix on it goes to the
-- most experienced free signaller, then the most experienced man in the HQ,
-- then (trench) anyone, the same order vanilla uses.
-- classicSpecialists wraps findValidSiggy on top of this (loads after).
-- (From happiTweaks' script_modifiedFunctions.lua, moved 2026-12-08.)
-- =========================================================
local HF = happiFixes

local function bestBy(filter)
    local best, bestXp = 0, -1
    for _, t in ipairs(player.deployedTroops) do
        if t.health > 10 and t.onFire <= 0 and t.faction == "allied" and t.callID == 0
            and filter(t) and t.xp > bestXp then
            best, bestXp = t.id, t.xp
        end
    end
    return best
end

local vanillaFindValidSiggy = findValidSiggy
function findValidSiggy(...)
    if not HF.on("betterSiggy") then return vanillaFindValidSiggy(...) end
    local id = bestBy(function(t) return t.spec == "comms" end)
    if id == 0 then id = bestBy(inHQ) end
    if id == 0 and player.mnb2SubGame == 8 then id = bestBy(function() return true end) end
    return id
end
