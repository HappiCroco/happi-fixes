-- =========================================================
-- HAPPI FIXES: core (loaded first of this mod's files)
-- Fixes for vanilla bugs, each an option (config.toml). Split out of
-- happiTweaks on 2026-12-08 so the fixes can be played without the tweaks.
-- Needs no other mod: options are read here, not through modLibrary.
-- Fixes with a file of their own: coverFix, vehicleTurnFix (script_vehicleTurn),
-- betterSiggy (script_signaller), crewCamNets + netsStayPut (script_crewCamNets), meleeItems (script_melee),
-- parrySprites, vehicleSpotFix + wreckRelease (script_vehicleTargets), ribbonPages, treeGhosts. Fixes that are only a qm.toml patch (its comments explain them):
-- rightCtrlFix, tacReloadCost, converterGear (gearTo below). qm.toml also tidies
-- createSS's double health add (same +90 as vanilla, in one line; no option).
-- =========================================================
happiFixes = happiFixes or {}
local HF = happiFixes

-- The mod id (QuarterMaster keeps options under it). The registry only lists lowercase ids, so it is
-- happi-fixes since 1.0.1; the Lua global stays happiFixes.
HF.MOD = "happi-fixes"

-- Used when QuarterMaster has no saved value yet. Keep in step with config.toml.
local DEFAULTS = {
    coverFix = true,
    vehicleTurnFix = true,
    betterSiggy = true,
    crewCamNets = false,
    netsStayPut = true,
    treeGhosts = true,
    rightCtrlFix = true,
    tacReloadCost = true,
    meleeItems = true,
    converterGear = true,
    parrySprites = true,
    vehicleSpotFix = true,
    wreckRelease = true,
    ribbonPages = true,
    debug = false,
}

-- Raw option value. Read when needed, never once at load, so changes apply live.
function HF.option(id)
    local qm = rawget(_G, "QM")
    local qs = type(qm) == "table" and type(rawget(qm, "settings")) == "table" and qm.settings[HF.MOD]
    if type(qs) == "table" and qs[id] ~= nil then return qs[id] end
    return DEFAULTS[id]
end

-- Checkbox option as a boolean (QM stores checkboxes as true/false or 1/0).
function HF.on(id)
    local v = HF.option(id)
    return v == true or v == 1
end

-- Prints only while the mod's "debug" option is on. Never per frame or per shot.
function HF.debugLog(fmt, ...)
    if HF.on("debug") then
        print("[" .. HF.MOD .. "] " .. string.format(fmt, ...))
    end
end

-- converterGear: which soldier gets the gun a converter (createSS,
-- createVolksSturm, createOfficer) rolled for soldier i. Vanilla hands it to
-- player.deployedTroops[#player.deployedTroops], the last man in the list,
-- who may be a plain German or one of your own men (patched in qm.toml).
function HF.gearTo(i)
    if HF.on("converterGear") then return i end
    return #player.deployedTroops
end

return happiFixes
