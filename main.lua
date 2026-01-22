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

function random_board(c_a)
  love.graphics.setCanvas(c_a)
    love.graphics.setShader(Noise)
      Noise:send("seed", os.clock())
      Noise:send("density", 0.5)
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
  Framerate = 60

  Noise = love.graphics.newShader(noise:read("a"))
  Life  = love.graphics.newShader(life:read("a"))

  CanvasA = love.graphics.newCanvas(CanvasWidth, CanvasHeight)
  CanvasB = love.graphics.newCanvas(CanvasWidth, CanvasHeight)

  CanvasA:setFilter("nearest", "nearest")
  CanvasB:setFilter("nearest", "nearest")

  CanvasA:setWrap("repeat", "repeat")
  CanvasB:setWrap("repeat", "repeat")
end

function love.keyreleased(k)
  if k == 'p' or k == "space" then
    Pause = not Pause
  elseif k == 'r' then
    CanvasA = random_board(CanvasA)
    Generations = 0
  elseif k == "backspace" then
    love.graphics.setCanvas(CanvasA)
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
    CanvasB, CanvasA = advance_life(CanvasA, CanvasB)
    Generations = Generations + 1
  end
end

function love.update(dt)
  WIDTH  = love.graphics.getWidth()
  HEIGHT = love.graphics.getHeight()
  DTAcc = DTAcc + dt
  local _, count, finished = coroutine.resume(cell_count, CanvasWidth, CanvasHeight, CanvasA)
  if finished then
    CellCount = count
  end
  if DTAcc >= 1 / Framerate and not Pause then
    CanvasB, CanvasA = advance_life(CanvasA, CanvasB)
    Generations = Generations + 1

    DTAcc = 0
  end
end

function love.draw()
  love.graphics.draw(CanvasA, 0, 0, 0, (WIDTH) / CanvasWidth, (HEIGHT) / CanvasHeight)
  love.graphics.print("Cell count: " .. CellCount, 0, 0)
  love.graphics.print("Generation: " .. Generations, 0, 15)
end
