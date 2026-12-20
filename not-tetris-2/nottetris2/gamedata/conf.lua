function love.conf(t)
	t.version = "11.5"
	t.identity = "not_tetris_2"
	t.window.title = "Not Tetris 2"
	t.window.width = 640
	t.window.height = 480
	t.window.msaa = 0
	t.window.vsync = 1
	t.window.fullscreen = true
	t.window.fullscreentype = "desktop"
	t.window.usedpiscale = false
	t.modules.joystick = true
end
