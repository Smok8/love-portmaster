function startup()

  -- GAME WINDOW CONFIGURATION

  -- Window title
  love.window.setTitle("CAVERN")

  -- Window icon
  local icon = love.image.newImageData('sprites/newPlayer2/helmet.png')
  love.window.setIcon(icon)

  -- Game resolution
  gameWidth = 1152
  gameHeight = 768

  scale = 1 -- adjusts game window to screen size
  offset = 0.8 -- window size relative to scale

  -- On the web (love.js), the canvas size is fixed by conf.lua and there is
  -- no desktop to query, so skip the dynamic resize. Native LÖVE behavior is
  -- unchanged.
  -- PortMaster (Smok): ventana fija 640x480 (RG40XX H). El contenido
  -- 1152x768 escala a 640x427; la cámara ve algo más de alto, sin bandas
  -- en partida. La interfaz se centra con bandY en main.lua.
  scale = math.min(640 / gameWidth, 480 / gameHeight)
  bandY = (480 - gameHeight * scale) / 2
  love.window.setMode(640, 480, {fullscreen = false,
    fullscreentype = "desktop", resizable = false, borderless = false,
    vsync = true})


  -- GAME SETUP

  -- Physics setup
  -- Windfield is a library that makes LOVE's physics easier to work with
  -- https://github.com/SSYGEN/windfield
  local wf = require("source/libraries/windfield")
  world = wf.newWorld(0, 0, true) -- No gravity, bodies can sleep
  gravWorld = wf.newWorld(0, 1000, true)

  -- Global sound variable, game starts with it on
  soundOn = true

  -- Requires all global source files
  require("source/startup/main_require")
  getGlobals()
  require("source/handheld")

  -- Sets first map of the game
  changeToMap("rmMainMenu")

  -- Start the music!
  soundManager:startMusic("menu")
end

-- This function resets all values after the game is completed
function reinit()
  gameStateInit()
  player.weapon = 0
  player.health = gameState.player.maxHealth
end
