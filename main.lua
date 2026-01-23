function cell_count(w, h, c)
  while true do
    local alive = 0
    
    local c_data = c:newImageData()
    for x = 0, w - 1, 2 do
      for y = 0, h - 1, 2 do
        local pix, _, _, _ = c_data:getPixel(x, y)
        alive = alive + pix
      end
    end

    coroutine.yield(alive, false)

    for x = 1, w - 1, 2 do
      for y = 1, h - 1, 2 do
        local pix, _, _, _ = c_data:getPixel(x, y)
        alive = alive + pix
      end
    end

    coroutine.yield(alive, true)
  end
end

local cell_count = coroutine.create(cell_count)

function random_board(c_a, n)
  n = 1 - n
  love.graphics.setCanvas(c_a)
    love.graphics.setShader(Noise)
      Noise:send("seed", os.clock())
      Noise:send("density", n)
      love.graphics.rectangle("fill", 0, 0, CanvasWidth, CanvasHeight)
    love.graphics.setShader()
  love.graphics.setCanvas()

  return c_a
end

function advance_life(c_a, c_b)
    love.graphics.setCanvas(c_b)
      love.graphics.setShader(Life)
        love.graphics.draw(c_a)
      love.graphics.setShader()
    love.graphics.setCanvas()

    return c_a, c_b
end

function love.update(dt)
  WIDTH  = love.graphics.getWidth()
  HEIGHT = love.graphics.getHeight()
  DTAcc = DTAcc + dt
  local _, count, finished = coroutine.resume(cell_count, CanvasWidth, CanvasHeight, CanvasB.canvas)
  if finished then
    CellCount = count
  end
  if DTAcc >= 1 / Framerate and not Pause then
    CanvasB.canvas, CanvasA.canvas = advance_life(CanvasA.canvas, CanvasB.canvas)
    Generations = Generations + 1
    
    DTAcc = 0
  end
end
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
  Framerate = 60

  Noise = love.graphics.newShader(noise:read("a"))
  Life  = love.graphics.newShader(life:read("a"))

  CanvasA = {
    x_offset = function(w, h) return w / 4 end,
    y_offset = function(w, h) return h / 9 end,
    x_warp   = function(w, h) return (w * (3/4 - 1/20)) / CanvasWidth end,
    y_warp   = function(w, h) return (h * (7/9)) / CanvasHeight end,
    canvas   = love.graphics.newCanvas(CanvasWidth, CanvasHeight)
  }
  CanvasB = {
    x_offset = function(w, h) return w / 4 end,
    y_offset = function(w, h) return h / 9 end,
    x_warp   = function(w, h) return (w * (3/4 - 1/20)) / CanvasWidth end,
    y_warp   = function(w, h) return (h * (7/9)) / CanvasHeight end,
    canvas   = love.graphics.newCanvas(CanvasWidth, CanvasHeight)
  }

  CanvasA.canvas:setFilter("nearest", "nearest")
  CanvasB.canvas:setFilter("nearest", "nearest")

  CanvasA.canvas:setWrap("repeat", "repeat")
  CanvasB.canvas:setWrap("repeat", "repeat")
end

function love.keyreleased(k)
  if k == 'p' or k == "space" then
    Pause = not Pause
  elseif k == 'r' then
    CanvasA.canvas = random_board(CanvasA.canvas, 0.5)
    Generations = 0
  elseif k == "backspace" then
    love.graphics.setCanvas(CanvasA.canvas)
      love.graphics.clear()
    love.graphics.setCanvas()

    Generations = 0
    CellCount = 0

    Pause = true
  elseif k == '+' then
    Framerate = Framerate + 5
  elseif k == '-' then
    Framerate = Framerate - 5
  elseif Pause and k == "right" then
    CanvasB.canvas, CanvasA.canvas = advance_life(CanvasA.canvas, CanvasB.canvas)
    Generations = Generations + 1
  end
end

function love.update(dt)
  WIDTH  = love.graphics.getWidth()
  HEIGHT = love.graphics.getHeight()
  DTAcc = DTAcc + dt
  local _, count, finished = coroutine.resume(cell_count, CanvasWidth, CanvasHeight, CanvasB.canvas)
  if finished then
    CellCount = count
  end
  if DTAcc >= 1 / Framerate and not Pause then
    CanvasB.canvas, CanvasA.canvas = advance_life(CanvasA.canvas, CanvasB.canvas)
    Generations = Generations + 1
    
    DTAcc = 0
  end
end

function love.draw()
  local m_x, m_y = love.mouse.getPosition()
  local offset_x = CanvasA.x_offset(WIDTH, HEIGHT)
  local offset_y = CanvasA.y_offset(WIDTH, HEIGHT)
  local warp_x = CanvasA.x_warp(WIDTH, HEIGHT)
  local warp_y = CanvasA.y_warp(WIDTH, HEIGHT)

  love.graphics.draw(CanvasA.canvas,
    offset_x,
    offset_y,
    0,
    warp_x,
    warp_y
  )

  -- Highlight cell under mouse if within canvas area
  if
    m_x >= offset_x and
    m_x <= offset_x + warp_x * CanvasWidth and
    m_y >= offset_y and
    m_y <= offset_y + warp_y * CanvasHeight
  then
    local cx = math.floor((m_x - offset_x) / warp_x)
    local cy = math.floor((m_y - offset_y) / warp_y)
    local screen_x = offset_x + cx * warp_x
    local screen_y = offset_y + cy * warp_y
    love.graphics.setColor(0, 1, 0, 0.5) -- semi-transparent green
    love.graphics.rectangle("fill", screen_x, screen_y, warp_x, warp_y)
    love.graphics.setColor(1, 1, 1, 1)
  end

  love.graphics.rectangle("line",
    offset_x,
    offset_y,
    warp_x * CanvasWidth,
    warp_y * CanvasHeight
  )

  love.graphics.print("Cell count: " .. CellCount, 0, 0)
  love.graphics.print("Generation: " .. Generations, 0, 15)
end
