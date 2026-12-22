-- repairParts in the real game window: steps for the co-op mod's screen test
-- (../../mnb-coop/tests/screentest; its header and build.py say how to run it).
--   STEPS_FILE=<this file> MODS=happi-fixes QM_DUMP=<build.py's folder> lovec <stage>
-- The game's own damage functions break a Sherman's parts; its own toolbox order mends them.
return function(T)
    local STEPS, check = T.STEPS, T.check
    for _, name in ipairs({ "classic", "refit", "off", "campaign" }) do T.ORDER[#T.ORDER + 1] = name end
    local HF = happiFixes
    local WATCHED = { "speed", "pivotSpeed", "track", "wheel", "coax", "abandonned", "turretSpeed", "vehicleFOV", "turretFOV", "antena",
        "cannonAmmo", "bodyGun" }
    local man, tank, sound

    local function numbers(v)
        local n = {}
        for _, f in ipairs(WATCHED) do n[f] = v[f] end
        return n
    end
    local function same(v, n)
        for _, f in ipairs(WATCHED) do if v[f] ~= n[f] then return false, f .. " " .. tostring(v[f]) .. " not " .. tostring(n[f]) end end
        return true, ""
    end
    local function park(v)
        v.x, v.y = player.screenx + 640, player.screeny + 360
        v.targetx, v.targety, v.moving, v.currentSpeed, v.operationalTimer = v.x, v.y, 0, 0, 999
        man.x, man.y = v.x - 90, v.y
        man.targetx, man.targety, man.moving, man.health, man.toolBox, man.pinned, man.retreating, man.confused = man.x, man.y, 0, 100, 1, 0, 0, 0
    end
    -- one toolbox job, from the order to its end; true when it was taken
    local function repair()
        park(tank)
        ClassicRepairs.order(man.id, tank.x, tank.y)
        if not tank.classicRepair then return false end
        for _ = 1, 50 do ClassicRepairs.update(0.1) end
        return tank.classicRepair == nil
    end

    function STEPS.classic()
        menuPage = 1
        T.rested()
        T.clickOn("menu_classic")
        T.rested()
        T.clickOn("mnb2SubDeploy1")
        T.untilTrue("the battle", 20, function() return player.gameState == 0 end)
        T.seconds(1)
        for _, d in ipairs(player.deployedTroops) do if d.faction == "allied" and d.playerControlled == 1 then man = d end end
        spawnSherman()
        tank = player.deployedVehicles[#player.deployedVehicles]
        park(tank)
        T.frames(3)
        sound = numbers(tank)
        check(not repair(), "sound and at full health: nothing to repair, as ever")

        coaxHit({ tag = "tiger" }, tank)
        viewPortHit({ tag = "tiger" }, tank)
        check(tank.coax == 0 and tank.vehicleFOV == sound.vehicleFOV / 2 and HF.broken(tank), "coax and view port broken")
        park(tank)
        T.frames(3)
        T.shot("broken")
        check(repair(), "at full health the toolbox starts now")
        check(tank.coax == sound.coax and tank.vehicleFOV == sound.vehicleFOV / 2, "one job: the coax, not yet the port")
        check(not tank.damageList:find("Coax") and tank.damageList:find("View port"), "and off the card's list")
        T.shot("fixed")
        check(repair(), "a second job")
        local ok, why = same(tank, sound)
        check(ok, "all sound again " .. why)
        check(tank.damageList == "" and tank.hfParts == nil and not repair(), "and nothing left to repair")

        -- the engine and the tracks both hold the speed, in either order
        engineHit({}, tank) engineHit({}, tank) mobilityHit({}, tank)
        check(tank.speed == 0 and tank.track == 0, "engine hit twice, then the tracks blown")
        repair()
        check(tank.speed == sound.speed / 4 and tank.track == sound.track, "tracks first: it crawls (" .. tank.speed .. ")")
        repair()
        check(tank.speed == sound.speed, "then the engine: full speed")
        mobilityHit({}, tank) engineHit({}, tank)
        repair()
        check(tank.speed == sound.speed / 2, "tracks, then engine: the tracks mended")
        repair()
        ok, why = same(tank, sound)
        check(ok and tank.damageList == "", "sound again " .. why)

        turretHit({}, tank) turretHit({}, tank) mainGunHit({}, tank) radioHit({}, tank)
        for _ = 1, 3 do repair() end
        ok, why = same(tank, sound)
        check(ok and not HF.broken(tank), "gun, turret (hit twice) and radio: three jobs " .. why)

        commanderWounded({}, tank)
        check(not HF.broken(tank) and not repair() and tank.damageList:find("Commander"), "a wounded commander is no job for a toolbox")
        tank.health = tank.maxHealth - 40
        coaxHit({ tag = "tiger" }, tank)
        local hp = tank.health
        repair()
        check(tank.health > hp and tank.coax == sound.coax, "hurt and broken: health and a part in one job")
        check(HF.repairText(0, "machine gun") == "Fixed the machine gun" and HF.repairText(12, nil) == classicRepairCompleteTxt:format(12), "its words")
        -- the damage survives a save: only plain tables on the vehicle
        coaxHit({ tag = "tiger" }, tank)
        check(type(tank.hfParts.sound) == "table" and getmetatable(tank.hfParts) == nil, "kept in the save")
        repair()
    end

    function STEPS.refit()
        coaxHit({ tag = "tiger" }, tank)
        engineHit({}, tank)
        tank.module, tank.coax = 3, 0 -- (as a halftrack given another gun, one without a coax)
        repair()
        check(tank.coax == 0 and tank.speed == sound.speed, "fitted out anew: its old gun doesn't come back, the engine does")
        tank.module, tank.coax = 0, sound.coax
        tank.damageList = ""
    end

    function STEPS.off()
        QM.settings["happi-fixes"] = QM.settings["happi-fixes"] or {}
        QM.settings["happi-fixes"].repairParts = false
        tank.health = tank.maxHealth
        coaxHit({ tag = "tiger" }, tank)
        check(tank.coax == 0 and not repair() and tank.coax == 0, "option off: the game's own rule")
        QM.settings["happi-fixes"].repairParts = nil
        tank.coax = sound.coax
    end

    function STEPS.campaign() -- the other rule: a full repair gives a new vehicle
        local kind = player.gameType
        player.gameType = 0
        park(tank)
        tank.damageList = ""
        coaxHit({ tag = "tiger" }, tank)
        viewPortHit({}, tank)
        local mx, my = tank.x - player.screenx, tank.y - player.screeny
        mousePrompt, mousePrompter, mousePromptLock = 84, man.id, 0
        selectionX, selectionY, buttons = mx, my, {}
        love.mousereleased(mx, my, 1, false, 1)
        local v = player.deployedVehicles[#player.deployedVehicles]
        check(v.tag == "sherman" and v.coax == sound.coax and v.damageList == "" and not HF.broken(v),
            "Campaign, at full health: the toolbox gives a whole Sherman")
        player.gameType = kind
        mousePrompt = 0
    end
end
