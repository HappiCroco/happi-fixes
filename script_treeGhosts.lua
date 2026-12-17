-- =========================================================
-- MEN SEEN UNDER TREES (option treeGhosts)
-- The game draws the trees after the soldiers (drawState0, drawFiles.lua: the forest loop
-- after the building roofs), so a man under a tree is hidden and the player has to guess
-- where he is. While the trees are drawn, a shader fades each tree in a soft circle around
-- every allied soldier on screen: he shows through the leaves like a ghost, and the rest of
-- the tree is drawn as before. Enemies stay hidden. Nothing about the soldier's own drawing
-- is touched, so it works with any look mod (German Side, Modular Soldiers).
-- Called from two patches in qm.toml, around the forest loop.
-- =========================================================
local HF = happiFixes

-- inner: radius (world px) where the tree is most see-through; outer: where it is solid again;
-- alpha: how much of the tree is left over the man (0 = none, 1 = all); max: men a frame.
HF.TREE_GHOST = { inner = 20, outer = 40, alpha = 0.2, max = 64 }

local SHADER = [[
uniform vec2 hfMen[64];
uniform int hfCount;
uniform float hfInner;
uniform float hfOuter;
uniform float hfAlpha;
vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc)
{
    vec4 c = Texel(tex, tc) * color;
    float a = 1.0;
    for (int i = 0; i < 64; i++) {
        if (i >= hfCount) break;
        a = min(a, mix(hfAlpha, 1.0, smoothstep(hfInner, hfOuter, distance(sc, hfMen[i]))));
    }
    c.a *= a;
    return c;
}
]]

local shader -- nil: not built yet; false: could not be built (the option then does nothing)
local function getShader()
    if shader == nil then
        local ok, made = pcall(love.graphics.newShader, SHADER)
        shader = ok and made or false
        if not ok then print("[" .. HF.MOD .. "] treeGhosts: no shader (" .. tostring(made) .. ")") end
    end
    return shader or nil
end

local active, before = false, nil

local function begin()
    local sh = getShader()
    if not sh or type(player) ~= "table" or type(player.deployedTroops) ~= "table" then return end
    local g, C = love.graphics, HF.TREE_GHOST
    -- screen pixels: the shader's screen coordinates are in pixels of what is drawn to
    local canvas = g.getCanvas()
    local dpi = canvas and canvas:getDPIScale() or g.getDPIScale()
    local w, h = g.getPixelDimensions()
    if canvas then w, h = canvas:getPixelDimensions() end
    local x0, y0 = g.transformPoint(0, 0)
    local x1, y1 = g.transformPoint(1, 0)
    local scale = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) * dpi
    if scale <= 0 then scale = dpi end
    local reach = C.outer * scale
    local men, n = {}, 0
    for _, t in ipairs(player.deployedTroops) do
        if t.faction == "allied" and t.dead == 0 and t.state ~= "dead"
            and type(t.x) == "number" and type(t.y) == "number" then
            local sx, sy = g.transformPoint(t.x, t.y)
            sx, sy = sx * dpi, sy * dpi
            if sx > -reach and sx < w + reach and sy > -reach and sy < h + reach then
                n = n + 1
                men[n] = { sx, sy }
                if n >= C.max then break end
            end
        end
    end
    if n == 0 then return end
    sh:send("hfMen", unpack(men))
    sh:send("hfCount", n)
    sh:send("hfInner", C.inner * scale)
    sh:send("hfOuter", C.outer * scale)
    sh:send("hfAlpha", C.alpha)
    before = g.getShader()
    g.setShader(sh)
    active = true
end

-- before the forest loop
function HF.treeGhostsBegin()
    active = false
    if not HF.on("treeGhosts") then return end
    local ok, err = pcall(begin)
    if not ok then
        shader = false -- one error and it stays off for the session, so it can't spam
        print("[" .. HF.MOD .. "] treeGhosts off: " .. tostring(err))
    end
end

-- after the forest loop
function HF.treeGhostsEnd()
    if active then
        love.graphics.setShader(before)
        active, before = false, nil
    end
end
