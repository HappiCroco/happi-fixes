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
