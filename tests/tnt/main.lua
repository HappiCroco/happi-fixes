-- tntLeftovers (script_tntLeftovers.lua) in the REAL game, headless:   lovec tests/tnt
local HERE = (love.filesystem.getSource():gsub("\\", "/"):gsub("/+$", ""))
local BASE = HERE .. "/../../"
local WORKSPACE = HERE:gsub("/GitHub/published/happi%-fixes/tests/tnt$", "")

function love.load()
    local H = assert(loadfile(WORKSPACE .. "/GitHub/workspace/mnb-tools/tools/vcBot/headless.lua"))()
    local say, passed, failed = H.print, 0, 0
    local function check(ok, what) if ok then passed = passed + 1 else failed = failed + 1 say("FAIL " .. what) end end
    H.VANILLA = WORKSPACE .. "/game-versions/current"
    love.math.setRandomSeed(3) math.randomseed(3)
    H.install()
    assert(loadstring(H.readFile(H.VANILLA .. "/main.lua"), "@main.lua"))()
    for k, v in pairs(_G) do
        if type(k) == "string" and k:match("^steam") and type(v) == "function" then _G[k] = function() end end
    end
    for _, name in ipairs({ "happiFixes", "tntLeftovers" }) do
        assert(H.readFile(BASE .. "qm.toml"):find('require("includes/mods/happiFixes/' .. name .. '")', 1, true), name .. " is not in qm.toml")
        assert(loadfile(BASE .. "script_" .. name .. ".lua"), "script_" .. name)()
    end
    love.load()
    menuPage, player.gameState = 1, 1
    for _ = 1, 2 do love.update(1 / 30) end
    menu_classicButton()
    mnb2SubDeploy1Button()
    assert(player.gameState == 0 and player.gameType == 1, "Classic did not start")

    local blasts, realExplosion = 0, createExplosion
    createExplosion = function(tag, ...) if tag == "tntExplosion" then blasts = blasts + 1 end return realExplosion(tag, ...) end
    local function count(name) local n = 0 for _, d in ipairs(player.deco) do if d.name == name then n = n + 1 end end return n end
    local function run(seconds) for _ = 1, seconds * 20 do player.gameState, player.deployTimer = 0, 0 love.update(0.05) end end
    local last -- (one man of yours far behind: with nobody left the match is lost)
    for _, d in ipairs(player.deployedTroops) do if d.faction == "allied" and d.playerControlled == 1 then last = last or d end end
    assert(last, "no man of yours")
    local function field()
        last.x, last.y, last.targetx, last.targety, last.health, last.maxHealth = 30, 700, 30, 700, 1e9, 1e9
        player.deployedTroops, player.deployedVehicles, player.delayedAction = { last }, {}, {}
        player.buildings, player.groundType, player.placeables, player.deco = {}, {}, {}, {}
        love.update(0.05)
        blasts = 0
    end
    -- an engineer of theirs beside a building of yours, and the game's own rule
    local function charge()
        spawnAxisTroops(2000, 300, "")
        local d = table.remove(player.deployedTroops)
        d.x, d.y, d.shovel = 2000, 300, 1
        player.buildings = { { name = "tinyHouse", x = 2040, y = 300, cheeseID = 1 } }
        palisadeDemolish(d)
        player.buildings = {}
    end

    field()
    charge()
    check(count("tnt2") == 1, "he sets a charge")
    run(5)
    placeTnt(6000, 300) -- (one of yours, far off, five seconds later)
    check(count("tnt2") == 1 and count("tnt") == 1 and blasts == 0, "both tick")
    run(5.5)
    check(blasts == 1 and count("tnt2") == 0, "his goes off, and is gone from the ground: " .. count("tnt2"))
    check(count("tnt") == 1, "yours still lies there")
    run(5)
    check(blasts == 2 and count("tnt") == 0, "until it goes off too")

    -- the game without it
    QM = { settings = { ["happi-fixes"] = { tntLeftovers = false } } }
    field()
    charge()
    placeTnt(6000, 300)
    for _, a in ipairs(player.delayedAction) do if a.arg1 == 6000 then a.timer = a.timer + 30 end end
    run(10.5)
    say(("the game's own way: %d blast, %d of theirs left on the ground, %d of yours to be seen"):format(blasts, count("tnt2"), count("tnt")))
    check(blasts == 1 and count("tnt2") == 1 and count("tnt") == 0, "turned off: the bug is back")

    -- a battle loaded with spent ones lying about, and one that still ticks
    QM = nil
    field()
    charge()
    local spent = {}
    for i = 1, 25 do spent[i] = { name = "tnt2", x = 3000 + i * 40, y = 200, size = 7, rotation = 0 } end
    spent[#spent + 1] = player.deco[1]
    spent[#spent + 1] = { name = "crater", x = 100, y = 100, size = 7, rotation = 0 }
    mnbCoop = { battle = { viewing = true } }
    player.deco = spent
    love.update(0.05)
    check(count("tnt2") == 26, "a co-op teammate's window: left to the host")
    mnbCoop = nil
    local again = {}
    for i, d in ipairs(spent) do again[i] = d end
    player.deco = again
    love.update(0.05)
    check(count("tnt2") == 1 and count("crater") == 1, "the 25 spent ones are gone, the one that ticks and the rest stay: " .. count("tnt2"))
    run(10.5)
    check(blasts == 1 and count("tnt2") == 0, "and it goes off")

    say(("tnt: %d passed, %d failed"):format(passed, failed))
    os.exit(failed == 0 and 0 or 1)
end
