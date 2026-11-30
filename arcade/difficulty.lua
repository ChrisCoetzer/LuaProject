local difficulty = {
    names = { "Easy", "Medium", "Hard" },
    default = "Medium",
}

local settings = {
    Easy = { wordleGuesses = 8, memoryPairs = 3, memoryColumns = 3, memoryCardSize = 100 },
    Medium = { wordleGuesses = 6, memoryPairs = 6, memoryColumns = 4, memoryCardSize = 90 },
    Hard = { wordleGuesses = 4, memoryPairs = 12, memoryColumns = 6, memoryCardSize = 80 },
}

function difficulty.get(name)
    return assert(settings[name], "Unknown difficulty: " .. tostring(name))
end

return difficulty
