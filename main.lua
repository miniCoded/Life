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
function updateGame(grid, width, height)
	local new_state = {}
	local getNeighbors = function(cell_x, cell_y)
		local alive_neighbors = 0
		-- Return the values of the neighbors.
		-- We are using toroidal geometry here, so we have to so som wrapping.
		-- Lua's 1-index is not helpful, but thanks to the modulo operation it's possible to do the wrapping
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
				table.insert(new_state[y], 1)
			else
				table.insert(new_state[y], v)
			end
		end
	end

	return new_state
end

function love.load()
	-- Global declarations
	
	-- Game starts paused
	Pause = true
	Iterations = 0
	AliveCells = 0
	Grid = {
		x = 50,
		y = 50,
		grid = {},
	}

	-- Init the grid with all zeroes
	for y = 1, Grid.y, 1 do
		table.insert(Grid.grid, {})
		
		for _ = 1, Grid.x, 1 do
			table.insert(Grid.grid[y], 0)
		end
	end
end

function love.keyreleased(k)
	print(k, Pause)
	if k == 'p' then
		Pause = not Pause
	else
		if k == 'r' then
			print("Shuffling...")
			for y, column in ipairs(Grid.grid) do
				for x, _ in ipairs(column) do
					Grid.grid[y][x] = math.floor(math.random() + 0.5)
				end
			end

			print("Finished shuffling")

			for y, column in ipairs(Grid.grid) do
				for x, v in ipairs(column) do
					if v == 1 then
						io.write("\x1b[47m  \x1b[0m")
					else
						io.write("\x1b[40m  \x1b[0m")
					end
				end
				io.write('\n')
			end
		elseif k == "right" then
			print("Advancing life...")
			local new_state = updateGame(Grid.grid, Grid.x, Grid.y)
			Grid.grid = new_state
			print("Finished iteration")
			for y, column in ipairs(Grid.grid) do
				for x, v in ipairs(column) do
					if v == 1 then
						io.write("\x1b[47m  \x1b[0m")
					else
						io.write("\x1b[40m  \x1b[0m")
					end
				end
				io.write('\n')
			end
		end
	end
end

function love.update(dt)
	if (Pause) then
	else
	end
end

function love.draw()
	
end
