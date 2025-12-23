
local player = {
    x = 80,
    y = 0,
    width = 1,
    height = 1,
    velocityY = 0,
    isJumping = false,
    hitbox = {
        width = 0.8,
        height = 0.8,
        offsetX = 0.1,
        offsetY = 0.1
    }
}

local showBoxes = false

local ground = { y = 0, height = 40 }
local obstacles = {}
local spawnTimer = 0
local spawnInterval = 1.5
local gameSpeed = 300
local score = 0
local highScore = 0
local gameOver = false
local gravity = 1200
local jumpForce = -500

local images = {}
local dinoScale = 1

function love.load()
    love.window.setTitle("Haxmas :3") --change to your games name
    
    images.dino = love.graphics.newImage("assets/dino.png")
    images.cactus = love.graphics.newImage("assets/cactus.png")
    
    local targetHeight = 60
    dinoScale = targetHeight / images.dino:getHeight()
    player.width = images.dino:getWidth() * dinoScale
    player.height = targetHeight
    
    ground.y = love.graphics.getHeight() - ground.height
    player.y = ground.y - player.height + 1
    
    love.graphics.setFont(love.graphics.newFont(20))
end

function spawnObstacle()
    local obstacle = {
        x = love.graphics.getWidth(),
        width = 30,
        height = 50,
        hitbox = {
            width = 0.6,
            height = 0.8,
            offsetX = 0.2,
            offsetY = 0.1
        }
    }
    obstacle.y = ground.y - obstacle.height + 1
    table.insert(obstacles, obstacle)
end

function checkCollision(a, b)
    return a.x < b.x + b.width and
           a.x + a.width > b.x and
           a.y < b.y + b.height and
           a.y + a.height > b.y
end

function checkObstacleCollision(player, obstacle)
    local pbox = {
        x = player.x + player.hitbox.offsetX * player.width,
        y = player.y + player.hitbox.offsetY * player.height,
        width = player.hitbox.width * player.width,
        height = player.hitbox.height * player.height
    }
    
    local obox = {
        x = obstacle.x + obstacle.hitbox.offsetX * obstacle.width,
        y = obstacle.y + obstacle.hitbox.offsetY * obstacle.height,
        width = obstacle.hitbox.width * obstacle.width,
        height = obstacle.hitbox.height * obstacle.height
    }
    
    return checkCollision(pbox, obox)
end

function love.update(dt)
    if gameOver then return end
    
    score = score + dt * 10
    gameSpeed = 300 + score * 0.5
    
    if player.isJumping then
        player.velocityY = player.velocityY + gravity * dt
        player.y = player.y + player.velocityY * dt
        
        if player.y >= ground.y - player.height then
            player.y = ground.y - player.height + 1
            player.isJumping = false
            player.velocityY = 0
        end
    end
    
    spawnTimer = spawnTimer + dt
    if spawnTimer >= spawnInterval then
        spawnTimer = 0
        spawnInterval = math.random(10, 20) / 10
        spawnObstacle()
    end
    
    for i = #obstacles, 1, -1 do
        local obs = obstacles[i]
        obs.x = obs.x - gameSpeed * dt
        
        if obs.x + obs.width < 0 then
            table.remove(obstacles, i)
        end
        
        if checkObstacleCollision(player, obs) then
            gameOver = true
            if score > highScore then
                highScore = score
            end
        end
    end
end

function love.draw()
    love.graphics.clear(1, 1, 1)
    
    love.graphics.setColor(0, 0, 0)
    love.graphics.line(0, ground.y, love.graphics.getWidth(), ground.y)
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(images.dino, player.x, player.y, 0, dinoScale, dinoScale)
    
    if showBoxes then
        love.graphics.setColor(1, 0, 0)
        love.graphics.rectangle("line",
            player.x + player.hitbox.offsetX * player.width,
            player.y + player.hitbox.offsetY * player.height,
            player.hitbox.width * player.width,
            player.hitbox.height * player.height)
        love.graphics.setColor(1, 1, 1)
    end

    for _, obs in ipairs(obstacles) do
        love.graphics.draw(images.cactus, obs.x, obs.y, 0,
            obs.width / images.cactus:getWidth(),
            obs.height / images.cactus:getHeight())
        if showBoxes then
            love.graphics.setColor(1, 0, 0)
            love.graphics.rectangle("line",
                obs.x + obs.hitbox.offsetX * obs.width,
                obs.y + obs.hitbox.offsetY * obs.height,
                obs.hitbox.width * obs.width,
                obs.hitbox.height * obs.height)
            love.graphics.setColor(1, 1, 1)
        end
    end
    
    love.graphics.setColor(0, 0, 0)
    love.graphics.print("Score: " .. math.floor(score), 10, 10)
    love.graphics.print("High Score: " .. math.floor(highScore), 10, 35)
    
    if gameOver then
        love.graphics.setColor(0, 0, 0, 0.7)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
        
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("GAME OVER", love.graphics.getWidth() / 2 - 60, love.graphics.getHeight() / 2 - 30)
        love.graphics.print("Press SPACE to restart", love.graphics.getWidth() / 2 - 100, love.graphics.getHeight() / 2 + 10)
    end
end

function love.keypressed(key)
    if key == "space" or key == "up" then
        if gameOver then
            restartGame()
        elseif not player.isJumping then
            player.isJumping = true
            player.velocityY = jumpForce
        end
    end

    if key == "s" then
        showBoxes = not showBoxes
    end
    
    if key == "escape" then
        love.event.quit()
    end
end

function restartGame()
    gameOver = false
    score = 0
    obstacles = {}
    spawnTimer = 0
    gameSpeed = 300
    player.y = ground.y - player.height + 1
    player.isJumping = false
    player.velocityY = 0
end