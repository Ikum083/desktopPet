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

function love.load()
  love.window.setTitle("MyPet")
  love.window.setMode(200, 200, { borderless = true })
  local hwnd = ffi.C.FindWindowA(nil, "MyPet")

  -- transparent: make the window layered, then hide pure magenta
  local style = ffi.C.GetWindowLongA(hwnd, -20)
  ffi.C.SetWindowLongA(hwnd, -20, bit.bor(style, 0x80000))
  ffi.C.SetLayeredWindowAttributes(hwnd, 0xFF00FF, 0, 1)

  -- on top: -1 means "topmost"; 3 means keep current size and position
  ffi.C.SetWindowPos(hwnd, ffi.cast("void*", -1), 0, 0, 0, 0, 3)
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

  if love.keyboard.isDown("d") then
    speedX = 200
  else if love.keyboard.isDown("a") then
    speedX = -200
  else
    speedX = 0
  end
end

  love.window.setPosition(x, math.floor(y), display)
end

function love.draw()
  love.graphics.clear(1, 0, 1)  -- magenta, which becomes invisible
  love.graphics.circle("fill", 100, 100, 50)  -- your pet goes here
end

function love.keypressed(key)
  if key == "space" then 
    speedY = -700
  end
end