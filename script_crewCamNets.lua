-- =========================================================
-- CREWS LAY CAM NETS (option crewCamNets, Classic)
-- Vanilla only lets a cam net be laid with a soldier within 100 px of the
-- spot (alliedNearby2), yet crewed vehicles count toward the 6-man rule and
-- only a net hides them. With the option on, a crewed allied vehicle within
-- 100 px counts as a helper too. A net laid that close also covers it, since
-- underCamNet checks the vehicle's centre against the net's 100 px radius.
-- Called from the patched placement check in main.lua (qm.toml).
-- (From happiTweaks' script_modifiedFunctions.lua, moved 2026-12-08.)
-- =========================================================
local HF = happiFixes

function HF.camNetHelpers(x, y)
    local helpers = alliedNearby2(x, y)
    if helpers > 0 or not HF.on("crewCamNets") then return helpers end
    for _, v in ipairs(player.deployedVehicles) do
        if v.faction == "allied" and v.health > 0 and (v.gunner or 0) + (v.driver or 0) > 0
            and distanceCheck(x, y, v.x, v.y) < 100 then
            helpers = helpers + 1
        end
    end
    return helpers
end

-- =========================================================
-- NETS STAY WHERE LAID (option netsStayPut)
-- QuarterMaster 2's own map runtime (QM.Map, "qm:map") wraps createMNB2CamNet at each
-- battle start and, through QM.Map.clear_net, shoves a net laid over a building out into
-- the open (found 2026-12-16: a net laid on a house landed 140 px left, 40 px down). The
-- game lets a net go anywhere, so with the option on clear_net does nothing. Its wrapper
-- looks clear_net up on each call, so swapping the field is enough.
-- =========================================================
local function keepNets()
    local qm = rawget(_G, "QM")
    local map = type(qm) == "table" and rawget(qm, "Map")
    if type(map) ~= "table" or type(map.clear_net) ~= "function" or map.hfNetsStayPut then return end
    local qmClearNet = map.clear_net
    map.hfNetsStayPut = true
    map.clear_net = function(e, ...)
        if HF.on("netsStayPut") then return false end
        return qmClearNet(e, ...)
    end
end
keepNets()
HF.keepNets = keepNets
