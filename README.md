
## Lua Programs

`program1_demo.lua` - This file demonstrates four Lua data types: number, string, boolean, and table. It also demonstrates two built-in operations or methods for each data type.

`program2_demo.lua` - This file demonstrates major Lua data structures and control structures, including an array-style table, a struct-style table, a for loop, and an anonymous function.

`program3_demo.lua` - This file demonstrates cooperative concurrency in Lua by using coroutines as a simple producer/consumer scheduler.

## Install Lua

```powershell
winget install DEVCOM.Lua
```

Close and reopen the terminal, then check the install:

```powershell
lua -v
```

## Run the Programs

```powershell
lua ./program1_demo.lua
```

```powershell
lua ./program2_demo.lua
```

```powershell
lua ./program3_demo.lua
```

## Lua Mini Arcade

The Lua Mini Arcade is a GUI-based application developed using **LÖVE (Love2D)**.

The arcade includes three games:
- Wordle
- Sudoku
- Memory Match

### Requirements

- LÖVE (Love2D) 11.5
- Git (for cloning and updating the repository)

Download LÖVE for your operating system:
https://love2d.org/

**Note:** LÖVE includes its own Lua runtime, so a separate Lua installation is not required to run the arcade.

### Getting Started

**1. Clone the repository**

```bash
git clone https://github.com/ChrisCoetzer/LuaProject.git
cd LuaProject
```

If you already have the repository, pull the latest changes:

```bash
git switch main
git pull origin main
```

**2. Install LÖVE**

Download and install LÖVE for your operating system from the official website.

**3. Run the arcade**

Open the `arcade` folder using LÖVE.

Alternatively, if the `love` command is available in your terminal, run this from the project's root directory:

```bash
love arcade
```

For additional instructions, visit:
https://love2d.org/wiki/Getting_Started

### Difficulty

Choose Easy, Medium, or Hard on the main menu by clicking or using the left and right arrow keys. The selection applies to every game and stays selected when returning to the menu.

| Difficulty | Wordle guesses | Sudoku puzzles | Memory Match |
| --- | --- | --- | --- |
| Easy | 8 | 10 easy puzzles | 3 pairs (3 columns, 2 rows) |
| Medium | 6 | 10 medium puzzles | 6 pairs (4 columns, 3 rows) |
| Hard | 4 | 10 hard puzzles | 12 pairs (6 columns, 4 rows) |

Wordle uses five-letter words at every difficulty. A completed round opens the results screen, including the answer after a Wordle round. Press Enter there to play the same game again at the same difficulty, S to view statistics, or Escape to return to the menu. If saving fails, press Enter in the game to retry; the completion time stays fixed.

Memory Match counts each pair of card flips as one move. Press R during a round to restart at the same difficulty. Restarting or leaving an unfinished game does not save a result.

Each Sudoku round randomly picks one of 10 puzzles for the selected difficulty. Click a cell or margin box, then use 1–9 to toggle numbers. Multiple numbers in a cell act as notes. Use Backspace or Delete to clear the selection's notes. A solved puzzle saves its difficulty and completion time. Escape returns to the menu and discards an unfinished round.

To test the completion flow on Windows, launch the arcade from PowerShell:

```powershell
$env:SUDOKU_TEST_BYPASS = '1'
love arcade
Remove-Item Env:SUDOKU_TEST_BYPASS
```

Press **F9** during a Sudoku round to solve the board and save a result through the normal stats flow.

### Project Structure

```text
LuaProject/
├── README.md
├── program1_demo.lua
├── program2_demo.lua
├── program3_demo.lua
└── arcade/
    ├── json.lua
    ├── main.lua
    ├── menu.lua
    ├── results.lua
    ├── stats.lua
    ├── stats_screen.lua
    ├── sudoku.lua
    ├── sudoku_puzzles.lua
    ├── test_stats.lua
    └── wordle.lua
```

### Development Status

- **Main Menu:** Basic GUI and game navigation implemented.
- **Wordle:** Playable at three difficulties, with saved win/loss statistics.
- **Sudoku:** Playable at three difficulties, with saved completion stats.
- **Memory Match:** Playable at three board sizes, with saved completion time and moves.

The current GUI is a basic starting point and may be modified or improved as development continues.

## Results and Gameplay Statistics

Run `love arcade` from the repository root. At the main menu:

- Press **R** to preview a sample results screen. Demo results never enter saved statistics.
- Press **S** to view statistics for Wordle, Sudoku, and Memory Match.
- Press **Escape** to return to the menu.

Statistics start empty. They include games played, wins, losses, win percentage,
average completion time, and fastest winning time for each game.
Average completion time includes wins and losses; fastest time includes wins only.
Each game also shows how many rounds you won at each difficulty.

### Connecting a Game

When a round ends, call:

```lua
local results = require("results")

local ok, message = results.complete(roundId, {
    game = "wordle", -- "wordle", "sudoku", or "memory"
    difficulty = "Medium", -- "Easy", "Medium", or "Hard"
    won = true,
    elapsedSeconds = 95,
    attempts = 4 -- optional nonnegative integer: guesses or moves
})
if not ok then
    -- Display the error and allow the player to retry saving.
    print(message)
end
```

Call `stats.nextRoundId(game)` when starting each new round, and keep that
same ID when retrying its completion. Load statistics before starting a round
so the ID does not collide with saved rounds. Repeated calls with the
same ID will not count the round twice. The first successfully saved result wins.
The next update switches to the results screen after a successful save.
Measure elapsed time in each game; difficulty labels come from the difficulty module.
Abandoned rounds should not call `complete`.

### Storage

`stats.lua` uses LÖVE's save directory, not the repository, for `results.json`.
The save contains a version and completed results keyed by round ID. No database
or downloaded dependencies are required. The included JSON codec supports the
objects and primitive values used by this format, not general JSON arrays/null.
Missing saves start empty; unreadable or invalid saves show a warning.
Failed writes return an error and roll back the new result in memory.

### Running the Statistics Tests

From the repository root, run:

```powershell
lua arcade/test_stats.lua
```

Expected output: `Results and statistics checks passed`.

### Running the Difficulty Integration Tests

From the repository root, run:

```powershell
lua arcade/test_difficulty.lua
```

Expected final output: `Difficulty integration checks passed`.
These tests use an in-memory LÖVE stub and do not change your saved statistics.
They exercise menu selection, all three games at every difficulty, results,
restarts, failed-save retries, and persistence. Shared difficulty settings live
in `arcade/difficulty.lua`.
