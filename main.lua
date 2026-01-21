if os.getenv("LOCAL_LUA_DEBUGGER_VSCODE") == "1" then
  require("lldebugger").start()
end

--[[
p     = Pause/Resume
right = next iteration
r     = randomize (only avaiable in Pause)
+     = increase game speed
-     = decrease game speed
]]
-- x - 1 == 0
local drawBoard = require("board")

function updateGame(grid, width, height, batch)
	AliveCells = 0
	local new_state = {}
	local getNeighbors = function(cell_x, cell_y)
		local alive_neighbors = 0
		-- Return the values of the neighbors.
		-- We are using toroidal geometry here, so we have to so som wrapping.
		-- Lua's 1-index is not helpful, but thanks to the modulo operation it's possible to do the wrapping
		-- Whenever a number reaches a certain modulo, it wraps down to 0, or if it is negative,
		-- it jumps up to the nearest value to the modulo
		local neighbors = {
			{ grid[((cell_y - 2) % height + 1)][((cell_x - 2) % width + 1)], grid[(cell_y - 2) % height + 1][cell_x], grid[(cell_y - 2) % height + 1][(cell_x % width) + 1] },
			{ grid[cell_y][(cell_x - 2) % width + 1],                        0,                                       grid[cell_y][(cell_x % width) + 1] },
			{ grid[cell_y % height + 1][(cell_x - 2) % width + 1],           grid[cell_y % height + 1][cell_x],       grid[cell_y % height + 1][(cell_x % width) + 1] },
		}

		for _, column in ipairs(neighbors) do
			for _, v in ipairs(column) do
				if v == 1 then
					alive_neighbors = alive_neighbors + 1
				end
			end
		end

		return alive_neighbors
	end

	for y, column in ipairs(grid) do
		table.insert(new_state, {})
		for x, v in ipairs(column) do
			local alive_neighbors = getNeighbors(x, y)

			if alive_neighbors < 2 or alive_neighbors > 3 then
				table.insert(new_state[y], 0)
			elseif alive_neighbors == 3 then
				AliveCells = AliveCells + 1
				table.insert(new_state[y], 1)
			else
				AliveCells = AliveCells + v
				table.insert(new_state[y], v)
			end
		end
	end

	return new_state
end

function love.load()
	-- Global declarations
	DTAcc = 0
	Framerate = 60
	-- Constants
	WIDTH  = love.graphics.getWidth()
	HEIGHT = love.graphics.getHeight()

	-- Game starts paused
	Pause      = true
	Iterations = 0
	AliveCells = 0
	Grid       = {
		x = 50,
		y = 50,
		grid = {},
		block_size = 10
	}

	BoardCanvas = nil

	-- Init the grid with all zeroes
	for y = 1, Grid.y, 1 do
		table.insert(Grid.grid, {})

		for _ = 1, Grid.x, 1 do
			table.insert(Grid.grid[y], 0)
		end
	end

	BoardCanvas = drawBoard(Grid)
end

function love.keyreleased(k)
	if k == 'p' or k == "space" then
		Pause = not Pause
	elseif k == '+' then
		Framerate = Framerate + 5
	elseif k == '-' then
		Framerate = Framerate - 5
	elseif k == 'r' then
		Iterations = 0
		for y, column in ipairs(Grid.grid) do
			for x, _ in ipairs(column) do
				local v = math.floor(love.math.random() + 0.5)
				AliveCells = AliveCells + v
				Grid.grid[y][x] = v
			end
			BoardCanvas = drawBoard(Grid)
		end
	elseif Pause then
		if k == "right" then
			Iterations = Iterations + 1
			local new_state = updateGame(Grid.grid, Grid.x, Grid.y)
			Grid.grid = new_state
			BoardCanvas = drawBoard(Grid)
		end
	end
end

function love.update(dt)
	DTAcc = DTAcc + dt
	
	if DTAcc >= 1/Framerate then
		if not Pause then
			Iterations = Iterations + 1
			local new_state = updateGame(Grid.grid, Grid.x, Grid.y)
			Grid.grid = new_state
			BoardCanvas = drawBoard(Grid)
		end
	end
end

-- 500 / b_size * n = y

function love.draw()
	love.graphics.print(math.min(math.floor(1/DTAcc), Framerate), 0, 0)
	love.graphics.print("Iterations: " .. Iterations, 0, 15)
	love.graphics.print("Cell count: " .. AliveCells, 0, 30)
	love.graphics.draw(BoardCanvas, (WIDTH - 500) / 2, (HEIGHT - 500) / 2, 0, 500 / (Grid.x * Grid.block_size), 500 / (Grid.y * Grid.block_size))

	if DTAcc >= 1/Framerate then
		DTAcc = 0
	end
end
