function love.conf(t)
    t.identity = "happiFixesTntTest"
    for _, m in ipairs({ "window", "graphics", "audio", "sound", "joystick", "touch", "video", "physics", "thread", "image", "font" }) do t.modules[m] = false end
end
function love.errorhandler(msg) -- (a test never waits on an error screen)
    io.write("ERROR " .. tostring(msg) .. "\n" .. debug.traceback("", 2) .. "\n")
    io.flush()
    os.exit(1)
end
