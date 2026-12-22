-- =========================================================
-- repairParts: the toolbox mends broken parts too (Classic, game 1.0)
-- Before 1.0 a vehicle repaired to full health was swapped for a new one, so its broken parts
-- were whole again. 1.0 repairs the vehicle itself (includes/classicRepairs.lua) and gives back
-- health only: a dead coax, a broken view port or a blown track stays for the rest of the battle,
-- and at full health the toolbox says there is nothing to repair (a player's report, 2026-12-22).
-- Here every repair job that is finished also mends one broken part, the worst first, and a job
-- can be started at full health while something is broken. The odds of using up the toolbox and
-- the 4 seconds are the game's.
--
-- The damage functions (vehicleEngine.lua: engineHit, coaxHit...) halve or zero numbers on the
-- vehicle. Each is wrapped: the healthy numbers are noted on the vehicle the first time they
-- change (vehicle.hfParts, saved with the battle) and put back by the repair.
-- Not mended: the crew (commander, loader), and what is gone (ammunition, fuel, the smoke).
-- In the Campaign the old way is still there (a full repair gives a new vehicle); it only learns
-- to start at full health (qm.toml).
-- =========================================================
local HF = happiFixes

-- the worst first. fields: what its hit changes; line: how the game lists it on the vehicle's card;
-- weapon: goes with the vehicle's fit (a halftrack given a new gun has a new coax too)
local PARTS = {
    { id = "tracks", hit = "mobilityHit", fields = { "speed", "pivotSpeed", "wheel", "track" }, line = "Mobility kill", name = "tracks" },
    { id = "gun", hit = "mainGunHit", fields = { "bodyGun", "cannonAmmo" }, line = "Main gun inoperable", name = "main gun", weapon = true },
    { id = "coax", hit = "coaxHit", fields = { "coax", "abandonned" }, line = "Coax inoperable", line2 = "Weapon system destroyed",
        name = "machine gun", weapon = true },
    { id = "turret", hit = "turretHit", fields = { "turretSpeed" }, line = "Turret damage x1", name = "turret", weapon = true },
    { id = "port", hit = "viewPortHit", fields = { "vehicleFOV", "turretFOV" }, line = "View port hit x1", name = "view port", weapon = true },
    { id = "engine", hit = "engineHit", fields = { "speed" }, line = "Engine hit x1", name = "engine" },
    { id = "radio", hit = "radioHit", fields = { "antena" }, line = "Radios destroyed", name = "radio" },
}

local function fit(v)
    return tostring(v.module or 0) .. "/" .. tostring(v.secondTurret or 0)
end

-- the vehicle's record, its weapon parts forgotten when it was fitted out anew since
local function record(v)
    local r = v.hfParts
    if type(r) ~= "table" or type(r.sound) ~= "table" or type(r.hits) ~= "table" then return nil end
    if r.fit ~= fit(v) then
        r.fit = fit(v)
        for _, p in ipairs(PARTS) do
            if p.weapon then
                r.hits[p.id] = nil
                for _, f in ipairs(p.fields) do r.sound[f] = nil end
            end
        end
    end
    return r
end

for _, p in ipairs(PARTS) do
    local vanilla = _G[p.hit]
    if type(vanilla) == "function" then
        _G[p.hit] = function(veh, target, ...)
            if type(target) ~= "table" or target.faction ~= "allied" or not HF.on("repairParts") then
                return vanilla(veh, target, ...)
            end
            local list, before = target.damageList, {}
            for _, f in ipairs(p.fields) do before[f] = target[f] end
            local result = vanilla(veh, target, ...)
            if target.damageList ~= list then -- (the game listed it: something did break)
                target.hfParts = record(target) or { fit = fit(target), sound = {}, hits = {} }
                local r = target.hfParts
                r.hits[p.id] = (r.hits[p.id] or 0) + 1
                for _, f in ipairs(p.fields) do
                    if target[f] ~= before[f] and r.sound[f] == nil then r.sound[f] = before[f] end
                end
            end
            return result
        end
    end
end

-- has it a broken part a toolbox can mend?
function HF.broken(v)
    if type(v) ~= "table" or not HF.on("repairParts") then return false end
    local r = record(v)
    return r ~= nil and next(r.hits) ~= nil
end

local function unlist(v, line)
    if not line or type(v.damageList) ~= "string" then return end
    local entry, from = "\n- " .. line, nil
    repeat
        from = v.damageList:find(entry, 1, true)
        if from then v.damageList = v.damageList:sub(1, from - 1) .. v.damageList:sub(from + #entry) end
    until not from
end

-- mends the worst broken part; its name, or nil when nothing is broken
function HF.mendPart(v)
    if not HF.broken(v) then return nil end
    local r = v.hfParts
    for _, p in ipairs(PARTS) do
        if r.hits[p.id] then
            r.hits[p.id] = nil
            for _, f in ipairs(p.fields) do
                if f ~= "speed" and r.sound[f] ~= nil then v[f], r.sound[f] = r.sound[f], nil end
            end
            -- the speed is both the engine's (halved a hit) and the tracks' (none without)
            if (p.id == "tracks" or p.id == "engine") and r.sound.speed ~= nil then
                v.speed = r.hits.tracks and 0 or r.sound.speed / 2 ^ (r.hits.engine or 0)
                if not r.hits.tracks and not r.hits.engine then r.sound.speed = nil end
            end
            unlist(v, p.line)
            unlist(v, p.line2)
            if next(r.hits) == nil then v.hfParts = nil end
            HF.debugLog("repairParts: %s of %s", p.name, tostring(v.callSign or v.tag))
            return p.name
        end
    end
end

-- what the finished job says over the vehicle
function HF.repairText(hp, part)
    if not part then return classicRepairCompleteTxt:format(hp) end
    local text = "Fixed the " .. part
    return hp > 0 and classicRepairCompleteTxt:format(hp) .. "\n" .. text or text
end

return HF
