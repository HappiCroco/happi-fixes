-- =========================================================
-- HAPPI FIXES: ribbonPages
-- The main menu's Career page has 72 ribbon slots, 12 rows of 6 (drawState1 draws them,
-- buttonUpdateMenu makes their tooltips; both loop "for i=1, 72, 1 do"), but the game has 96
-- ribbons, and mods can add more: past the 72nd, the rest are never shown. With more than 72,
-- a page switch appears beside the grid's top row and both loops start from the page's first
-- ribbon (qm.toml patches the two loops). With 72 or fewer nothing changes.
-- =========================================================
local HF = happiFixes

HF.RIBBON_SLOTS = 72
HF.ribbonPage = 0 -- the page shown, from 0
-- the switch: right of the grid's last column (its right edge is at x ~858), level with the
-- top row (y 251-279); the career skills start at x ~946
local SWITCH = { x = 864, y = 252, w = 74, h = 26 }

local function pages()
    local ribs = type(player) == "table" and player.ribs
    if type(ribs) ~= "table" or not HF.on("ribbonPages") then return 1 end
    return math.max(1, math.ceil(#ribs / HF.RIBBON_SLOTS))
end
HF.ribbonPages = pages

-- the first ribbon of the page shown (the patched loops run from it, 72 slots)
function HF.ribbonFrom()
    if HF.ribbonPage >= pages() then HF.ribbonPage = 0 end
    return HF.ribbonPage * HF.RIBBON_SLOTS + 1
end

-- the switch's click: the next page, round to the first
function hfRibbonPageButton()
    HF.ribbonPage = (HF.ribbonPage + 1) % pages()
    justClicked, buttoned = 1, 1
    local s = rawget(_G, "weaponInspect" .. (randNbr and randNbr(5) or 1))
    if s and s.clone then s:clone():play() end
    HF.debugLog("ribbon page %d of %d", HF.ribbonPage + 1, pages())
end

local function switchText()
    return "page " .. (HF.ribbonPage + 1) .. "/" .. pages() .. "  >"
end

local vanillaButtonUpdateMenu = buttonUpdateMenu
function buttonUpdateMenu(...)
    local results = { vanillaButtonUpdateMenu(...) }
    if menuPage == 2 and assessDetail == 0 and pages() > 1 and type(buttons) == "table" and Button then
        buttons[#buttons + 1] = Button.new(SWITCH.x, SWITCH.y, SWITCH.w, SWITCH.h, "hfRibbonPage", "active", true,
            "Ribbons, page " .. (HF.ribbonPage + 1) .. " of " .. pages() .. ": click for the next")
    end
    return unpack(results)
end

local vanillaDrawState1 = drawState1
function drawState1(...)
    local results = { vanillaDrawState1(...) }
    if menuPage == 2 and pages() > 1 and love.graphics then
        local lg = love.graphics
        local text, x, y = switchText(), SWITCH.x + 6, SWITCH.y + 5
        lg.setColor(0, 0, 0, 1) -- outlined like the game's own menu text
        for _, d in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }) do lg.print(text, x + d[1], y + d[2]) end
        lg.setColor(1, 1, 1, 1)
        lg.print(text, x, y)
    end
    return unpack(results)
end

return happiFixes
