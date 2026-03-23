local grid = {}
local blockSize = 30
local cols, rows = 10, 20
local currentPiece, nextPiece
local gameOver = false
local score = 0
local timer, speed = 0, 0.5

local tetrominoes = {
    { {1, 1, 1, 1} },
    { {1, 1}, {1, 1} }, 
    { {0, 1, 0}, {1, 1, 1} }, 
    { {1, 1, 0}, {0, 1, 1} },
    { {0, 1, 1}, {1, 1, 0} },
    { {1, 0, 0}, {1, 1, 1} },
    { {0, 0, 1}, {1, 1, 1} }  
}

function initGrid()
    for y = 1, rows do
        grid[y] = {}
        for x = 1, cols do
            grid[y][x] = 0
        end
    end
end

function newPiece()
    local shape = tetrominoes[math.random(#tetrominoes)]
    return { shape = shape, x = math.floor(cols / 2) - 1, y = 0 }
end

function checkCollision(piece, offsetX, offsetY)
    for y, row in ipairs(piece.shape) do
        for x, cell in ipairs(row) do
            if cell ~= 0 then
                local newX, newY = piece.x + x + offsetX, piece.y + y + offsetY
                if newX < 1 or newX > cols or newY > rows or (grid[newY] and grid[newY][newX] ~= 0) then
                    return true
                end
            end
        end
    end
    return false
end

function lockPiece()
    for y, row in ipairs(currentPiece.shape) do
        for x, cell in ipairs(row) do
            if cell ~= 0 then
                grid[currentPiece.y + y][currentPiece.x + x] = 1
            end
        end
    end
    clearLines()
    currentPiece = nextPiece
    nextPiece = newPiece()
    if checkCollision(currentPiece, 0, 0) then
        gameOver = true
    end
end

function clearLines()
    for y = rows, 1, -1 do
        local full = true
        for x = 1, cols do
            if grid[y][x] == 0 then
                full = false
                break
            end
        end
        if full then
            table.remove(grid, y)
            table.insert(grid, 1, {})
            for x = 1, cols do grid[1][x] = 0 end
            score = score + 10
        end
    end
end

function rotatePiece()
    local newShape = {}
    for x = 1, #currentPiece.shape[1] do
        newShape[x] = {}
        for y = #currentPiece.shape, 1, -1 do
            newShape[x][#currentPiece.shape - y + 1] = currentPiece.shape[y][x]
        end
    end
    local oldShape = currentPiece.shape
    currentPiece.shape = newShape
    if checkCollision(currentPiece, 0, 0) then
        currentPiece.shape = oldShape
    end
end

function love.load()
    love.window.setTitle("Tetris")
    love.window.setMode(cols * blockSize, rows * blockSize)
    initGrid()
    currentPiece = newPiece()
    nextPiece = newPiece()
end

function love.update(dt)
    if gameOver then return end

    timer = timer + dt
    if timer >= speed then
        timer = 0
        if not checkCollision(currentPiece, 0, 1) then
            currentPiece.y = currentPiece.y + 1
        else
            lockPiece()
        end
    end
end

function love.draw()
    love.graphics.setColor(0.2, 0.2, 0.2)
    for y = 1, rows do
        for x = 1, cols do
            love.graphics.rectangle("line", (x - 1) * blockSize, (y - 1) * blockSize, blockSize, blockSize)
            if grid[y][x] ~= 0 then
                love.graphics.setColor(1, 1, 1)
                love.graphics.rectangle("fill", (x - 1) * blockSize, (y - 1) * blockSize, blockSize, blockSize)
                love.graphics.setColor(0.2, 0.2, 0.2)
            end
        end
    end

    love.graphics.setColor(1, 0, 0)
    for y, row in ipairs(currentPiece.shape) do
        for x, cell in ipairs(row) do
            if cell ~= 0 then
                love.graphics.rectangle("fill", (currentPiece.x + x - 1) * blockSize, (currentPiece.y + y - 1) * blockSize, blockSize, blockSize)
            end
        end
    end

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Score: " .. score, 10, 10)
    if gameOver then
        love.graphics.printf("Game Over! Press R to Restart", 0, 250, cols * blockSize, "center")
    end
end

function love.keypressed(key)
    if key == "left" and not checkCollision(currentPiece, -1, 0) then
        currentPiece.x = currentPiece.x - 1
    elseif key == "right" and not checkCollision(currentPiece, 1, 0) then
        currentPiece.x = currentPiece.x + 1
    elseif key == "down" and not checkCollision(currentPiece, 0, 1) then
        currentPiece.y = currentPiece.y + 1
    elseif key == "up" then
        rotatePiece()
    elseif key == "r" then
        love.load()
    end
end
