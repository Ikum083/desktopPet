local hwnd

local ffi = require("ffi")
ffi.cdef[[
  void* FindWindowA(const char* cls, const char* title);
  long  GetWindowLongA(void* hwnd, int index);
  long  SetWindowLongA(void* hwnd, int index, long value);
  int   SetLayeredWindowAttributes(void* hwnd, uint32_t key, uint8_t alpha, uint32_t flags);
  int   SetWindowPos(void* hwnd, void* after, int x, int y, int w, int h, uint32_t flags);
]]

local x, y, display
local speedY = 0
local speedX = 0
local gravity = 1500
local decisionTimer = 0

function love.load()
  anim8 = require 'libraries/anim8'

  love.window.setTitle("MyPet")
  love.window.setMode(200, 200, { borderless = true })
  hwnd = ffi.C.FindWindowA(nil, "MyPet")

  -- transparent: make the window layered, then hide pure magenta
  local style = ffi.C.GetWindowLongA(hwnd, -20)
  ffi.C.SetWindowLongA(hwnd, -20, bit.bor(style, 0x80000))
  ffi.C.SetLayeredWindowAttributes(hwnd, 0xFF00FF, 0, 1)

  -- on top: -1 means "topmost"; 3 means keep current size and position
  ffi.C.SetWindowPos(hwnd, ffi.cast("void*", -1), 0, 0, 0, 0, 3)

  player = {
    x = 100,
    y= 100,
    direction = 1
  }
  player.idleSpriteSheet = love.graphics.newImage('sprites/Idle.png', { mipmaps = true })
  player.walkSpriteSheet = love.graphics.newImage('sprites/Walk.png', { mipmaps = true })

  player.spriteSheet = player.idleSpriteSheet

hardEdges = love.graphics.newShader[[
  vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {
    vec4 p = Texel(tex, uv);
    if (p.a < 0.5) discard;
    return vec4(p.rgb, 1.0) * color;
  }
]]
  player.idleGrid = anim8.newGrid(512, 512, player.idleSpriteSheet:getWidth(), player.idleSpriteSheet:getHeight())
  player.walkGrid = anim8.newGrid(512, 512, player.walkSpriteSheet:getWidth(), player.walkSpriteSheet:getHeight())
  player.idle = anim8.newAnimation(player.idleGrid('1-2', 1), 0.2)
  player.walk = anim8.newAnimation(player.walkGrid('1-4', 1), 0.2)

  player.anim = player.idle
end

function love.update(dt)
  dt = math.min(dt, 0.05)

  if not x then
    x, y, display = love.window.getPosition()
  end

  local _, screenHeight = love.window.getDesktopDimensions (display)
  local floor = screenHeight - love.graphics.getHeight() - 48

  speedY = speedY + gravity * dt
  y = y + speedY * dt

  x = x + speedX * dt

  if y >= floor then
    y = floor
    speedY = 0
  end

  decisionTimer = decisionTimer - dt
  if decisionTimer <= 0 then
    decisionTimer = love.math.random(1, 3)   -- stick with it for 1-3 seconds

    local decision = love.math.random(1, 10)
    if decision <= 2 then          -- 20%: walk right
      speedX = 200
      player.direction = 1
      player.anim = player.walk
      player.spriteSheet = player.walkSpriteSheet
    elseif decision <= 4 then      -- 20%: walk left
      speedX = -200
      player.direction = -1
      player.anim = player.walk
      player.spriteSheet = player.walkSpriteSheet
    else                           -- 60%: stand still
      speedX = 0
      player.anim = player.idle
      player.spriteSheet = player.idleSpriteSheet
    end
  end
  local screenWidth = love.window.getDesktopDimensions(display)

  local maxX = screenWidth - love.graphics.getWidth()
  if (x <= 0 and speedX < 0) or (x >= maxX and speedX > 0) then
    speedX = -speedX
    player.direction = -player.direction
  end

  x = math.max(0, math.min(x, screenWidth - love.graphics.getWidth()))

  love.window.setPosition(x, math.floor(y), display)
  ffi.C.SetWindowPos(hwnd, ffi.cast("void*", -1), 0, 0, 0, 0, 0x13)
  player.anim:update(dt)
end

function love.draw()
  love.graphics.clear(1, 0, 1)
  love.graphics.setShader(hardEdges)
  local s = 200 / 512
  player.anim:draw(player.spriteSheet, player.x, player.y, 0, s * player.direction, s, 256, 256)
  love.graphics.setShader()
end

function love.keypressed(key)
  if key == "space" then 
    speedY = -700
  end
end