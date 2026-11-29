local wordle = {}
local difficulties = require("difficulty")
local results = require("results")
local stats = require("stats")
local roundId, elapsed, finalResult, saveError

local currentGuess = ""
local currentRow = 1
local guesses = {}
local feedback = {}

-- List of possible words
local words = require("words")

local secretWord
local gameOver = false
local message = ""
local difficulty = difficulties.default
local maxGuesses = difficulties.get(difficulty).wordleGuesses

local function saveResult()
    local _, errorMessage = results.complete(roundId, finalResult)
    saveError = errorMessage
end

function wordle.update(dt)
    if not gameOver then elapsed = elapsed + dt end
end

-- Draw the Wordle screen
function wordle.draw()

    -- Wordle title
    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(titleFont)
    love.graphics.printf("WORDLE", 0, 50, 800, "center")

    love.graphics.setFont(buttonFont)
    love.graphics.printf(difficulty .. " - " .. maxGuesses .. " guesses", 0, 100, 800, "center")

    -- Wordle grid
    for row = 1, maxGuesses do
        for col = 1, 5 do
            local x = 280 + (col - 1) * 50
            local y = 150 + (row - 1) * 45

            -- Display color feedback
            if feedback[row] then
                local color = feedback[row][col]

                if color == "green" then
                    love.graphics.setColor(0.33, 0.55, 0.30)

                elseif color == "yellow" then
                    love.graphics.setColor(0.71, 0.62, 0.23)

                else
                    love.graphics.setColor(0.34, 0.35, 0.38)
                end

                love.graphics.rectangle("fill", x, y, 40, 40)
            end

            -- Draw tile outline
            love.graphics.setColor(1, 1, 1)
            love.graphics.rectangle("line", x, y, 40, 40)

            -- Display guessed letters
            local displayedGuess = guesses[row] or ""

            if row == currentRow then
                displayedGuess = currentGuess
            end

            if col <= #displayedGuess then
                local letter = displayedGuess:sub(col, col)
                love.graphics.printf(letter, x, y + 8, 40, "center")
            end
        end
    end

    -- Display game message
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(message, 0, 520, 800, "center")

    if gameOver then
        love.graphics.printf(
            saveError and (saveError .. " Press ENTER to retry saving.") or "Result saved",
            20, 550, 760, "center"
        )
    end

    love.graphics.printf(
        "Press ESC to return to menu", 0, 580, 800, "center"
    )
end

-- Handle letter input
function wordle.textinput(text)
    if not gameOver and currentRow <= maxGuesses
        and #currentGuess < 5
        and text:match("^[a-zA-Z]$") then

        currentGuess = currentGuess .. text:upper()
        message = ""
    end
end

-- Check whether the guess is a valid word
local function isValidWord(guess)
    for _, word in ipairs(words) do
        if guess == word then
            return true
        end
    end

    return false
end

-- Calculate color feedback
local function checkGuess(guess)
    local result = {}
    local used = {}

    -- Check correct positions
    for i = 1, 5 do
        local guessedLetter = guess:sub(i, i)
        local secretLetter = secretWord:sub(i, i)

        if guessedLetter == secretLetter then
            result[i] = "green"
            used[i] = true
        else
            result[i] = "gray"
        end
    end

    -- Check misplaced letters
    for i = 1, 5 do
        if result[i] ~= "green" then
            local guessedLetter = guess:sub(i, i)

            for j = 1, 5 do
                local secretLetter = secretWord:sub(j, j)

                if guessedLetter == secretLetter and not used[j] then
                    result[i] = "yellow"
                    used[j] = true
                    break
                end
            end
        end
    end

    return result
end

-- Reset the game
function wordle.reset(selectedDifficulty)
    difficulty = selectedDifficulty or difficulty
    maxGuesses = difficulties.get(difficulty).wordleGuesses
    roundId = stats.nextRoundId("wordle")
    elapsed, finalResult, saveError = 0, nil, nil
    currentGuess = ""
    currentRow = 1
    guesses = {}
    feedback = {}

    secretWord = words[love.math.random(#words)]

    gameOver = false
    message = ""
end

-- Handle keyboard actions
function wordle.keypressed(key)

    -- Keep the final result and round ID intact when retrying a failed save.
    if gameOver then
        if key == "return" and saveError then
            saveResult()
        end
        return
    end

    if key == "backspace" then
        currentGuess = currentGuess:sub(1, -2)
        message = ""

    elseif key == "return" then

        -- Check guess length
        if #currentGuess ~= 5 then
            message = "Enter a five-letter word!"
            return
        end

        -- Validate the word
        if not isValidWord(currentGuess) then
            message = "Word not in list!"
            return
        end

        -- Save guess and feedback
        guesses[currentRow] = currentGuess
        feedback[currentRow] = checkGuess(currentGuess)

        -- Check winning condition
        if currentGuess == secretWord then
            message = "You won!"
            gameOver = true

        -- Check losing condition
        elseif currentRow == maxGuesses then
            message = "You lost! The word was " .. secretWord
            gameOver = true
        end

        if gameOver then
            finalResult = { game = "wordle", difficulty = difficulty,
                won = currentGuess == secretWord, elapsedSeconds = elapsed,
                attempts = currentRow, answer = secretWord }
            saveResult()
        end

        -- Move to the next row
        currentRow = currentRow + 1
        currentGuess = ""
    end
end



return wordle
