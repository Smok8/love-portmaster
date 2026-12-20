function love.conf(t)
	t.version = "11.5"
	t.identity = "ortho_robot"
	t.window.title = "Ortho Robot"
	t.window.width = 640
	t.window.height = 480
	t.window.fullscreen = true
	t.window.fullscreentype = "desktop"
	t.window.vsync = 1
	t.window.usedpiscale = false
	t.modules.joystick = true
end
