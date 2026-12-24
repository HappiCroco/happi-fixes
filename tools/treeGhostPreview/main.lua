-- treeGhosts preview: the game's trees over the game's soldiers, as drawState0 draws them
-- (soldiers first, then each tree's shadow and the tree tinted HSL(175, 0, 175)), with the
-- option off (left) and on (right). One German (right edge of each half) stays hidden.
--   lovec tools/treeGhostPreview      -> tools/treeGhostPreview/out/tree_ghosts_x2.png
local HERE = (love.filesystem.getSource():gsub("[/\\]+$", ""))
local BASE = HERE .. "/../../"
local SRC = HERE .. "/../../../../../game-versions/current"

local function readImage(path)
    local f = assert(io.open(path, "rb"), "no " .. path)
    local data = love.image.newImageData(love.filesystem.newFileData(f:read("*a"), "x.png"))
    f:close()
    return love.graphics.newImage(data)
end

function love.load()
    os.execute('mkdir "' .. (HERE .. "/out"):gsub("/", "\\") .. '" 2>nul')
    local idle = readImage(SRC .. "/sprites/allied_idle.png")
    local aim = readImage(SRC .. "/sprites/allied_aim.png")
    local axis = readImage(SRC .. "/sprites/axis_aim.png")
    local trees = { readImage(SRC .. "/sprites/tree1.png"), readImage(SRC .. "/sprites/tree10.png"),
        readImage(SRC .. "/sprites/tree11.png"), readImage(SRC .. "/sprites/tree12.png") }

    happiFixes = {}
    assert(loadfile(BASE .. "script_happiFixes.lua"))()
    assert(loadfile(BASE .. "script_treeGhosts.lua"))()
    local HF = happiFixes
    QM = { settings = { ["happi-fixes"] = {} } }

    -- a patch of woods: men under trees, one between them, one German under the last tree
    local forest = {
        { img = 1, x = 120, y = 120, size = 10, rot = 0.3 },
        { img = 2, x = 300, y = 110, size = 12, rot = 1.2 },
        { img = 3, x = 200, y = 280, size = 11, rot = 2.5 },
        { img = 4, x = 400, y = 270, size = 10, rot = 0.8 },
    }
    player = { deployedTroops = {
        { faction = "allied", dead = 0, state = "idle", x = 115, y = 125, img = idle, rot = 0 },
        { faction = "allied", dead = 0, state = "aim", x = 140, y = 100, img = aim, rot = -0.4 },
        { faction = "allied", dead = 0, state = "aim", x = 300, y = 115, img = aim, rot = 0.2 },
        { faction = "allied", dead = 0, state = "idle", x = 210, y = 285, img = idle, rot = 1.6 },
        { faction = "allied", dead = 0, state = "idle", x = 250, y = 190, img = idle, rot = 0 },
        { faction = "axis", dead = 0, state = "aim", x = 405, y = 265, img = axis, rot = math.pi },
    } }

    local W, H, K = 520, 400, 2
    local canvas = love.graphics.newCanvas(W * 2 * K + 20, H * K)
    love.graphics.setCanvas(canvas)
    love.graphics.clear(0.10, 0.10, 0.10, 1)
    local function scene(ox, on)
        QM.settings["happi-fixes"].treeGhosts = on
        love.graphics.push()
        love.graphics.translate(ox, 0)
        love.graphics.scale(K, K)
        love.graphics.setColor(0.36, 0.40, 0.27, 1)
        love.graphics.rectangle("fill", 0, 0, W, H)
        love.graphics.setColor(1, 1, 1, 1)
        for _, t in ipairs(player.deployedTroops) do
            love.graphics.draw(t.img, t.x, t.y, t.rot, 1, 1, t.img:getWidth() / 2, t.img:getHeight() / 2)
        end
        HF.treeGhostsBegin()
        for _, f in ipairs(forest) do
            local img = trees[f.img]
            love.graphics.setColor(0, 0, 0, 50 / 255)
            love.graphics.draw(img, f.x + 15, f.y + 15, f.rot, f.size / 10, f.size / 10, img:getWidth() / 2, img:getHeight() / 2)
            love.graphics.setColor(175 / 255, 175 / 255, 175 / 255, 1)
            love.graphics.draw(img, f.x, f.y, f.rot, f.size / 10, f.size / 10, img:getWidth() / 2, img:getHeight() / 2)
        end
        HF.treeGhostsEnd()
        love.graphics.pop()
    end
    scene(0, false)
    scene(W * K + 20, true)
    love.graphics.setCanvas()
    local data = canvas:newImageData()
    local f = assert(io.open(HERE .. "/out/tree_ghosts_x2.png", "wb"))
    f:write(data:encode("png"):getString())
    f:close()
    print("written " .. HERE .. "/out/tree_ghosts_x2.png")
    love.event.quit(0)
end
