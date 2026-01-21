local function drawBoard(grid)

	local board_canvas = love.graphics.newCanvas(grid.x * grid.block_size, grid.y * grid.block_size)

	love.graphics.setCanvas(board_canvas)
		love.graphics.clear()
		for grid_y, column in ipairs(grid.grid) do
			for grid_x, v in ipairs(column) do
				if v == 1 then
					love.graphics.setColor(1, 1, 1)
				else
					love.graphics.setColor(0, 0, 0)
				end
				love.graphics.rectangle("fill", (grid_x - 1) * grid.block_size, (grid_y - 1) * grid.block_size, grid.block_size, grid.block_size)
			end
		end
		love.graphics.setColor(1, 1, 1)
		love.graphics.rectangle("line", 0, 0, grid.x * grid.block_size, grid.y * grid.block_size)

		love.graphics.setColor(1, 1, 1)
	love.graphics.setCanvas()

	return board_canvas
end

return drawBoard