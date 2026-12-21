-- =========================================================
-- VEHICLES TURN THE SHORT WAY (option vehicleTurnFix)
-- Vanilla (ai.lua, vehicle movement) turns a vehicle by checking
-- "intendedRotation > rotation" on angles kept in 0-360. So a vehicle at
-- 350 deg that wants 10 deg turns down through 340 degrees instead of up
-- through 20. While it turns it doesn't drive, so it also sits still for
-- the whole long spin.
-- Game 1.0 turns a driving vehicle the short way itself; qm.toml patches the
-- one turning step left (a stopped vehicle aiming its body gun) to call
-- happiFixes.turnVehicle() first. When the
-- option is on it turns by the shorter side and stops exactly on the
-- heading (no overshoot); when off it returns false and vanilla runs.
-- (Was happiTweaks' script_vehicleRotation.lua, moved 2026-12-08.)
-- =========================================================
local HF = happiFixes

local TWO_PI = 2 * math.pi

-- Returns true when it turned the vehicle this frame (vanilla's step is then skipped).
function HF.turnVehicle(veh, dt)
    if not HF.on("vehicleTurnFix") then return false end

    local rot = veh.rotation % TWO_PI
    local target = veh.intendedRotation % TWO_PI
    -- signed difference in (-pi, pi]: positive = turn up, negative = turn down
    local diff = (target - rot + math.pi) % TWO_PI - math.pi
    local step = veh.pivotSpeed * dt

    if math.abs(diff) <= step then
        rot = target
    elseif diff > 0 then
        rot = rot + step
    else
        rot = rot - step
    end
    veh.rotation = rot % TWO_PI
    -- vanilla's "is it turned yet" checks compare the raw numbers, so keep
    -- intendedRotation in the same 0-2pi range as rotation
    veh.intendedRotation = target
    return true
end
