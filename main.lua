-- Counts the alive cells on the screen. It finishes the counting once per two frames to improve performance.
local cell_count = coroutine.create(function (w, h, c)
  while true do
    local alive = 0
    local c_data = c:newImageData()

    for x = 0, w - 1, 2 do
      for y = 0, h - 1, 1 do
        local pix, _, _, _ = c_data:getPixel(x, y)
        alive = alive + pix
      end
    end

    coroutine.yield(alive, false)

    for x = 1, w - 1, 2 do
      for y = 0, h - 1, 1 do
        local pix, _, _, _ = c_data:getPixel(x, y)
        alive = alive + pix
      end
    end

    coroutine.yield(alive, true)
  end
end)

local function random_board(canvas, fill_ratio)
  fill_ratio = 1 - fill_ratio
  canvas:renderTo(function ()
    love.graphics.setShader(Noise)
      Noise:send("seed", os.clock())
      Noise:send("density", fill_ratio)
      love.graphics.rectangle("fill", 0, 0, CanvasWidth, CanvasHeight)
    love.graphics.setShader()
  end)

  return canvas
end

local function advance_life(source_canvas, target_canvas)
  target_canvas:renderTo(function ()
    love.graphics.setShader(Life)
      love.graphics.draw(source_canvas)
    love.graphics.setShader()
  end)

    return source_canvas, target_canvas
end

-- Detect if the mouse is in the board area.
local function in_board(canvas)
  local mouse_x, mouse_y = love.mouse.getPosition()
  -- Consider the offset of the board with respect to 0,0
  local offset_x = canvas.x_offset(WIDTH, HEIGHT)
  local offset_y = canvas.y_offset(WIDTH, HEIGHT)

  -- Account for the warping of the dimensions of the board
  local scale_x = canvas.x_warp(WIDTH, HEIGHT)
  local scale_y = canvas.y_warp(WIDTH, HEIGHT)

  return mouse_x >= offset_x and
    mouse_x <= offset_x + scale_x * CanvasWidth and
    mouse_y >= offset_y and
    mouse_y <= offset_y + scale_y * CanvasHeight
end

function love.load()
  local noise = assert(io.open("noise.glsl", "r"))
  local life = assert(io.open("life.glsl", "r"))

  Pause = true

  CellCount = 0
  Generations = 0

  WIDTH  = love.graphics.getWidth()
  HEIGHT = love.graphics.getHeight()

  CanvasWidth  = 50
  CanvasHeight = math.floor(CanvasWidth * (9/16))

  DTAcc     = 0
  TargetFramerate = 100
  RealFramerate = 0

  Noise = love.graphics.newShader(noise:read("a"))
  Life  = love.graphics.newShader(life:read("a"))

  -- The buffer to be displayed and drawn to
  CanvasA = {
    x_offset = function(w, h) return w / 4 end,
    y_offset = function(w, h) return h / 9 end,
    x_warp   = function(w, h) return (w * (3/4 - 1/20)) / CanvasWidth end,
    y_warp   = function(w, h) return (h * (7/9)) / CanvasHeight end,
    canvas   = love.graphics.newCanvas(CanvasWidth, CanvasHeight)
  }
  -- The computation buffer
  CanvasB = {
    x_offset = function(w, h) return w / 4 end,
    y_offset = function(w, h) return h / 9 end,
    x_warp   = function(w, h) return (w * (3/4 - 1/20)) / CanvasWidth end,
    y_warp   = function(w, h) return (h * (7/9)) / CanvasHeight end,
    canvas   = love.graphics.newCanvas(CanvasWidth, CanvasHeight)
  }

  CanvasA.canvas:setFilter("nearest", "nearest")
  CanvasB.canvas:setFilter("nearest", "nearest")

  -- Enable toroidal topology
  CanvasA.canvas:setWrap("repeat", "repeat")
  CanvasB.canvas:setWrap("repeat", "repeat")
end

function love.keyreleased(k)
  if k == 'p' or k == "space" then
    Pause = not Pause
  elseif k == 'r' then
    CanvasA.canvas = random_board(CanvasA.canvas, 0.37)
    Generations = 0
  elseif k == "backspace" then
    CanvasA.canvas:renderTo(function ()
      love.graphics.clear()
    end)

    Generations = 0
    CellCount = 0

    Pause = true
  elseif k == '+' then
    TargetFramerate = TargetFramerate + 5
  elseif k == '-' then
    TargetFramerate = TargetFramerate - 5
  elseif Pause and k == "right" then
    CanvasB.canvas, CanvasA.canvas = advance_life(CanvasA.canvas, CanvasB.canvas)
    Generations = Generations + 1
  end
end

function love.mousereleased(x, y)
  if in_board(CanvasA) then
    local offset_x = CanvasA.x_offset(WIDTH, HEIGHT)
    local offset_y = CanvasA.y_offset(WIDTH, HEIGHT)
    local scale_x = CanvasA.x_warp(WIDTH, HEIGHT)
    local scale_y = CanvasA.y_warp(WIDTH, HEIGHT)

    -- Get the cell at the cursor position
    local cell_x = math.floor((x - offset_x) / scale_x)
    local cell_y = math.floor((y - offset_y) / scale_y)

    local r, _, _, _ = CanvasA.canvas:newImageData():getPixel(cell_x, cell_y)

    CanvasA.canvas:renderTo(function ()
      love.graphics.setColor(1 - r, 1 - r, 1 - r, 1)
      love.graphics.rectangle("fill", cell_x, cell_y, 1, 1)
      love.graphics.setColor(1, 1, 1, 1)
    end)
  end
end

function love.update(dt)
  WIDTH  = love.graphics.getWidth()
  HEIGHT = love.graphics.getHeight()

  DTAcc = DTAcc + dt

  -- Resume the cell counting. It finishes every two frames.
  local _, count, finished = coroutine.resume(cell_count, CanvasWidth, CanvasHeight, CanvasA.canvas)

  if finished then
    CellCount = count
  end

  -- Framerate control. If the inverse of the target framerate is less or equal than te accumulated framerate, then advance the simulation.
  if DTAcc >= 1 / TargetFramerate and not Pause then
    CanvasB.canvas, CanvasA.canvas = advance_life(CanvasA.canvas, CanvasB.canvas)
    Generations = Generations + 1

    RealFramerate = dt

    DTAcc = 0
  end
end

function love.draw()
  local mouse_x, mouse_y = love.mouse.getPosition()
  local offset_x = CanvasA.x_offset(WIDTH, HEIGHT)
  local offset_y = CanvasA.y_offset(WIDTH, HEIGHT)
  local scale_x = CanvasA.x_warp(WIDTH, HEIGHT)
  local scale_y = CanvasA.y_warp(WIDTH, HEIGHT)

  love.graphics.draw(CanvasA.canvas,
    offset_x,
    offset_y,
    0,
    scale_x,
    scale_y
  )

  if in_board(CanvasA) then
    -- At first it may seem that the division and the multiplication cancel each other, but the division is inside a floor
    -- to account that the cells are discrete (a grid) and not continous
    local cell_x = math.floor((mouse_x - offset_x) / scale_x)
    local cell_y = math.floor((mouse_y - offset_y) / scale_y)
    local draw_x = offset_x + cell_x * scale_x
    local draw_y = offset_y + cell_y * scale_y
    love.graphics.setColor(0, 1, 0, 0.45)
    love.graphics.rectangle("fill", draw_x, draw_y, scale_x, scale_y)
    love.graphics.setColor(1, 1, 1, 1)
  end

  love.graphics.rectangle("line",
    offset_x,
    offset_y,
    scale_x * CanvasWidth,
    scale_y * CanvasHeight
  )

  love.graphics.print("Alive cells: " .. CellCount, 0, 0, 0, 1.5)
  love.graphics.print("Dead cells: " .. CanvasWidth * CanvasHeight - CellCount, 0, 15, 0, 1.5)
  love.graphics.print("Generation: " .. Generations, 0, 30, 0, 1.5)
  -- Only print the last 2 decimals
  love.graphics.print("Target framerate: " .. TargetFramerate .. " (" .. string.format(string.format("%%.%df", 2), 1/RealFramerate) .. ")", 0, 45, 0, 1.5)
end