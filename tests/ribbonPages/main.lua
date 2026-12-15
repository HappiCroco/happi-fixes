-- happiFixes ribbonPages: the Career page's 72 ribbon slots get pages past 72.   lovec tests/ribbonPages
local BASE = (love.filesystem.getSource():gsub("[/\\]+$", "")) .. "/../../"

function love.load()
    local ok = true
    local function check(c, m) if not c then ok = false; print("FAIL " .. m) end end

    -- the game's two loops, as qm.toml patches them (its payload, read from the file)
    local toml = assert(io.open(BASE .. "qm.toml")):read("*a")
    local header = toml:match('pattern = "for i=1, 72, 1 do"\nposition = "at"\npayload = "(.-)"\n')
    check(header, "the loop patch is in qm.toml")
    local shown
    local function gameLoop() -- drawState1's grid: which ribbons land in the 72 slots
        shown = {}
        local run = assert(loadstring("return function(add) " .. header .. " add(player.ribs[i]) end end"))()
        run(function(r) if r then shown[#shown + 1] = r end end)
    end
    function drawState1() gameLoop() end
    function buttonUpdateMenu() buttons = {} end
    Button = { new = function(x, y, w, h, label, status, over, tip) return { label = label, tip = tip } end }
    love.graphics = nil -- (the switch's text needs no checking here)

    assert(loadfile(BASE .. "script_happiFixes.lua"))()
    assert(loadfile(BASE .. "script_ribbonPages.lua"))()
    local HF = happiFixes
    menuPage, assessDetail = 2, 0

    local function ribbons(n) local t = {} for i = 1, n do t[i] = 1000 + i end return t end
    player = { ribs = ribbons(18) }
    drawState1()
    check(#shown == 18 and shown[1] == 1001, "18 ribbons: all on the page, from the first")
    buttonUpdateMenu()
    check(#buttons == 0, "no page switch with 72 or fewer")

    player.ribs = ribbons(98)
    drawState1()
    check(#shown == 72 and shown[72] == 1072, "98 ribbons: the first page shows 1-72")
    buttonUpdateMenu()
    check(#buttons == 1 and buttons[1].label == "hfRibbonPage" and buttons[1].tip:find("1 of 2"), "a page switch, page 1 of 2")
    check(type(_G.hfRibbonPageButton) == "function", "its click")
    hfRibbonPageButton()
    drawState1()
    check(#shown == 26 and shown[1] == 1073 and shown[26] == 1098, "page 2 shows 73-98")
    hfRibbonPageButton()
    drawState1()
    check(shown[1] == 1001, "and round to page 1 again")

    hfRibbonPageButton()
    player.ribs = ribbons(40) -- a smaller career loaded while on page 2
    drawState1()
    check(#shown == 40 and shown[1] == 1001, "back to page 1 when there is no page 2 any more")

    menuPage = 1
    player.ribs = ribbons(98)
    buttonUpdateMenu()
    check(#buttons == 0, "the switch only on the Career page")

    print(ok and "ribbonPages: all checks pass" or "ribbonPages: FAILED")
    love.event.quit(ok and 0 or 1)
end
