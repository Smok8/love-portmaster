function love.conf(t)
    t.identity = "vectorpinball"
    t.version = "11.5"
    t.window.title = "Vector Pinball"
    t.window.width = 640
    t.window.height = 480
    t.window.fullscreen = true
    t.window.fullscreentype = "desktop"
    t.window.vsync = 1
    t.window.usedpiscale = false
    t.window.resizable = false
    t.modules.joystick = true
    t.modules.physics = true
end
