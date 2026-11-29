local memory = {}
local difficulties = require("difficulty")
local results = require("results")
local stats = require("stats")
local difficulty = difficulties.default
local pairCount
local columns
local cardSize
local boardX
local roundId
local elapsed = 0
local moves = 0
local finished = false
local saveError
local finalResult
local gap = 14
local boardY = 135

local board = {}
local revealed = {}
local matched = {}
local firstCard = nil
local secondCard = nil
local lockInput = false
local flipTimer = 0
local message = ""

local function shuffleCards()
    board = {}
    for i = 1, pairCount do
        board[#board + 1] = i
        board[#board + 1] = i
    end

    for i = #board, 2, -1 do
        local j = love.math.random(i)
        board[i], board[j] = board[j], board[i]
    end
end

function memory.reset(selectedDifficulty)
    difficulty = selectedDifficulty or difficulty
    local settings = difficulties.get(difficulty)
    pairCount = settings.memoryPairs
    columns = settings.memoryColumns
    cardSize = settings.memoryCardSize
    boardX = (800 - (columns * cardSize + (columns - 1) * gap)) / 2
    roundId = stats.nextRoundId("memory")
    elapsed = 0
    moves = 0
    finished = false
    saveError = nil
    finalResult = nil
    shuffleCards()
    revealed = {}
    matched = {}
    firstCard = nil
    secondCard = nil
    lockInput = false
    flipTimer = 0
    message = "Find all " .. pairCount .. " pairs!"
end

local function cardPosition(index)
    local col = (index - 1) % columns
    local row = math.floor((index - 1) / columns)
    local x = boardX + col * (cardSize + gap)
    local y = boardY + row * (cardSize + gap)
    return x, y
end

local function saveResult()
    local _, errorMessage = results.complete(roundId, finalResult)
    saveError = errorMessage
end

local function countMatched()
    local total = 0
    for _, isMatched in pairs(matched) do
        if isMatched then
            total = total + 1
        end
    end
    return total
end

function memory.update(dt)
    if not finished then elapsed = elapsed + dt end
    if lockInput then
        flipTimer = flipTimer - dt
        if flipTimer <= 0 then
            revealed[firstCard] = false
            revealed[secondCard] = false
            firstCard = nil
            secondCard = nil
            lockInput = false
            message = "Try again!"
        end
    end
end

function memory.mousepressed(x, y, button)
    if button ~= 1 or lockInput or finished then
        return
    end

    for i = 1, #board do
        local cardX, cardY = cardPosition(i)

        if x >= cardX and x <= cardX + cardSize and y >= cardY and y <= cardY + cardSize then
            if matched[i] or revealed[i] then
                return
            end

            revealed[i] = true

            if firstCard == nil then
                firstCard = i
                message = "Pick one more card"
                return
            end

            secondCard = i
            moves = moves + 1

            if board[firstCard] == board[secondCard] then
                matched[firstCard] = true
                matched[secondCard] = true
                message = "Match!"
                firstCard = nil
                secondCard = nil

                if countMatched() == #board then
                    finished = true
                    message = "You won!"
                    finalResult = { game = "memory", difficulty = difficulty,
                        won = true, elapsedSeconds = elapsed, attempts = moves }
                    saveResult()
                end
            else
                lockInput = true
                flipTimer = 0.8
                message = "Not a match!"
            end

            return
        end
    end
end

function memory.keypressed(key)
    if finished then
        if saveError and key == "return" then saveResult() end
    elseif key == "r" then
        memory.reset()
    end
end

function memory.draw()
    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(titleFont or love.graphics.newFont(30))
    love.graphics.printf("MEMORY MATCH", 0, 35, 800, "center")

    love.graphics.setFont(buttonFont or love.graphics.newFont(18))
    love.graphics.printf(difficulty .. " - " .. pairCount .. " pairs | Moves: " .. moves, 0, 80, 800, "center")
    love.graphics.printf(message, 0, 108, 800, "center")

    for i = 1, #board do
        local cardX, cardY = cardPosition(i)

        local isVisible = revealed[i] or matched[i]

        if isVisible then
            love.graphics.setColor(1, 1, 1)
            love.graphics.rectangle("fill", cardX, cardY, cardSize, cardSize, 12, 12)
            love.graphics.setColor(0.2, 0.25, 0.3)
            love.graphics.printf(tostring(board[i]), cardX, cardY + (cardSize - 20) / 2, cardSize, "center")
        else
            love.graphics.setColor(0.35, 0.52, 0.86)
            love.graphics.rectangle("fill", cardX, cardY, cardSize, cardSize, 12, 12)
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf("?", cardX, cardY + (cardSize - 20) / 2, cardSize, "center")
        end
    end
    love.graphics.setColor(1, 1, 1)
    if saveError then
        love.graphics.printf(saveError .. " Press Enter to retry.", 20, 535, 760, "center")
    end
    love.graphics.printf("R: Restart | Esc: Menu", 0, 578, 800, "center")
end

return memory

