-- =========================================================
-- SOLDIERS VS VEHICLES (options vehicleSpotFix, wreckRelease)
-- Two bugs in soldierAI (ai.lua) that made soldiers ignore vehicles,
-- Goliaths most of all (15 of them come at once, last in the vehicle list).
-- Both are hooked from one-line patches in qm.toml.
--
-- vehicleSpotFix: when a soldier has no infantry target he loops over
-- player.deployedVehicles[u], but the "is it nearer?" check measures
-- player.deployedTroops[u], soldier number u. Past the end of the soldier
-- list that is nil (distance 99999), so those vehicles could never be picked;
-- below it, the pick depended on where an unrelated soldier stood.
-- The same option fixes the flamer's range check after the loop, which used
-- the loop's u after the loop had ended (nil), so flamers never took on
-- vehicles; it now measures the vehicle the soldier picked.
--
-- wreckRelease: a soldier aiming at a vehicle re-checks it each cycle. If it
-- is dead or out of sight, vanilla may change his pose but keeps aim = 1 and
-- the target. Wrecks stay in the vehicle list, so he re-checks the same wreck
-- forever and never looks for a new target (only a move order, a hotbar
-- grenade, a pin or a reload broke it). Semi-automatic and automatic weapons
-- were hit; bolt and pump guns drop their aim after every shot. The fix does
-- what the infantry branch does: out of sight drops the aim (he looks again
-- and finds it if it is still there), a dead vehicle is also forgotten.
-- =========================================================
local HF = happiFixes

-- vehicleSpotFix: the vehicle the distance check should measure, or nil for
-- vanilla's (soldier u).
function HF.spotVehicle(u)
    if HF.on("vehicleSpotFix") then return player.deployedVehicles[u] end
    return nil
end

-- vehicleSpotFix: the vehicle the flamer's range check should measure, or nil
-- for vanilla's.
function HF.pickedVehicle(soldier)
    if not HF.on("vehicleSpotFix") then return nil end
    local idx = convertedId2(soldier.targetPointer)
    if idx == -1 then return nil end
    return player.deployedVehicles[idx]
end

-- wreckRelease: called in the branch where the vehicle being aimed at is out
-- of sight or dead.
function HF.releaseVehicle(soldier)
    if not HF.on("wreckRelease") then return end
    local idx = convertedId2(soldier.targetPointer)
    local veh = idx ~= -1 and player.deployedVehicles[idx] or nil
    soldier.aim = 0
    if veh == nil or veh.dead ~= 0 or (veh.health or 0) <= 0 then
        soldier.targetPointer = 0
        HF.debugLog("%s let go of a dead %s", tostring(soldier.name), veh and tostring(veh.tag) or "vehicle")
    end
end
