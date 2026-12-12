function love.load()
    love.window.setTitle("Snake Game")

    cellSize = 20
    gridWidth = 30
    gridHeight = 20

    love.window.setMode(
        gridWidth * cellSize,
        gridHeight * cellSize
    )

    snake = {
        {x = 10, y = 10},
        {x = 9, y = 10},
        {x = 8, y = 10}
    }

    direction = "right"
    nextDirection = "right"

    score = 0
    gameOver = false

    spawnFood()

    timer = 0
    moveDelay = 0.15
end

function spawnFood()
    food = {
        x = love.math.random(1, gridWidth),
        y = love.math.random(1, gridHeight)
    }

    for _, segment in ipairs(snake) do
        if segment.x == food.x and segment.y == food.y then
            spawnFood()
            return
        end
    end
end

function love.update(dt)
    if gameOver then return end

    timer = timer + dt

    if timer >= moveDelay then
        timer = 0
        moveSnake()
    end
end

function moveSnake()
    direction = nextDirection

    local head = {
        x = snake[1].x,
        y = snake[1].y
    }

    if direction == "up" then
        head.y = head.y - 1
    elseif direction == "down" then
        head.y = head.y + 1
    elseif direction == "left" then
        head.x = head.x - 1
    elseif direction == "right" then
        head.x = head.x + 1
    end

    -- Wall collision
    if head.x < 1 or head.x > gridWidth
    or head.y < 1 or head.y > gridHeight then
        gameOver = true
        return
    end

    -- Check if food is eaten
    local ateFood = head.x == food.x and head.y == food.y

    -- Body collision
    local bodyLimit = #snake
    if not ateFood then
        bodyLimit = bodyLimit - 1
    end

    for i = 1, bodyLimit do
        if head.x == snake[i].x
        and head.y == snake[i].y then
            gameOver = true
            return
        end
    end

    table.insert(snake, 1, head)

    if ateFood then
        score = score + 10
        spawnFood()
    else
        table.remove(snake)
    end
end

function love.keypressed(key)
    if key == "up" or key == "w" then
        if direction ~= "down" then
            nextDirection = "up"
        end

    elseif key == "down" or key == "s" then
        if direction ~= "up" then
            nextDirection = "down"
        end

    elseif key == "left" or key == "a" then
        if direction ~= "right" then
            nextDirection = "left"
        end

    elseif key == "right" or key == "d" then
        if direction ~= "left" then
            nextDirection = "right"
        end

    elseif key == "r" and gameOver then
        love.load()
    end
end

function love.draw()
    -- Background
    love.graphics.setColor(0.08, 0.08, 0.08)
    love.graphics.rectangle(
        "fill", 0, 0,
        gridWidth * cellSize,
        gridHeight * cellSize
    )

    -- Draw snake
    love.graphics.setColor(0.2, 0.9, 0.3)

    for _, segment in ipairs(snake) do
        love.graphics.rectangle(
            "fill",
            (segment.x - 1) * cellSize,
            (segment.y - 1) * cellSize,
            cellSize - 2,
            cellSize - 2
        )
    end

    -- Draw food
    love.graphics.setColor(1, 0.2, 0.2)

    love.graphics.rectangle(
        "fill",
        (food.x - 1) * cellSize,
        (food.y - 1) * cellSize,
        cellSize - 2,
        cellSize - 2
    )

    -- Draw score
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Score: " .. score, 10, 10)

    -- Game over screen
    if gameOver then
        love.graphics.printf(
            "GAME OVER!\nFinal Score: " .. score ..
            "\nPress R to Restart",
            0,
            180,
            gridWidth * cellSize,
            "center"
        )
    end
end