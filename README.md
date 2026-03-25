TETRIS CLONE
Built with Lua & LOVE2D
Complete Developer Documentation
Technology: Lua 5.4 + LOVE2D 11.x
Document Version: 1.0  |  Last Updated: 2026
 
1. Title & Objective
Building Tetris in Lua with LOVE2D – A Hands-On 2D Game Development Guide
1.1 Technology Choice
This project uses Lua as the scripting language and LOVE2D (also written as "Love2D" or "löve") as the 2D game framework. Lua is a lightweight, fast, embeddable scripting language widely used in game development, and LOVE2D is an open-source framework that provides a complete set of modules for 2D game creation — including graphics rendering, input handling, audio, and physics.

1.2 Why This Stack?
•	Lua is beginner-friendly yet powerful enough for production games (used in Roblox, World of Warcraft, and many others).
•	LOVE2D has minimal boilerplate — a working game loop is possible in under 20 lines.
•	The framework is cross-platform (Windows, macOS, Linux, Android, iOS).
•	Lua + LOVE2D is a popular teaching tool for 2D game development concepts.

1.3 End Goal
The objective is to create a fully playable Tetris clone that demonstrates core 2D game development concepts including: grid-based game state management, piece collision detection, rotation logic, line clearing with score tracking, and a real-time game loop with keyboard input handling.

2. Quick Summary of the Technologies
2.1 Lua
Lua is a lightweight, high-level, dynamically-typed scripting language designed for embedded use in applications. First released in 1993 by PUC-Rio (Brazil), Lua is known for its simple syntax, small footprint (~280 KB), and fast execution via the LuaJIT compiler. It is used extensively in game scripting, embedded systems, and configuration files.

Real-world examples: Roblox uses Lua as its primary scripting language; World of Warcraft uses Lua for its UI addon system; Nginx uses Lua via the OpenResty module for server-side scripting.

2.2 LOVE2D (löve)
LOVE2D is a free, open-source framework for making 2D games in Lua. It exposes a clean, well-documented API covering graphics (love.graphics), input (love.keyboard, love.mouse), audio (love.audio), physics (love.physics), and more. The framework implements a standard game loop through three callback functions: love.load(), love.update(dt), and love.draw() — which developers override to build their game.

Used In	2D indie games, game jams (Ludum Dare), educational game dev projects, and rapid prototyping.

Real Example	Mari0 — a fan recreation of Super Mario Bros. with Portal mechanics — was built with LOVE2D and became one of the most well-known games made with the framework.

3. System Requirements
Requirement	Details
Operating System	Windows 10/11, macOS 10.12+, or Ubuntu 18.04+ (64-bit recommended)
Lua Version	Lua 5.1 or 5.4 (LOVE2D bundles its own Lua runtime — no separate install needed)
LOVE2D Version	11.4 or newer (tested on 11.5). Download from love2d.org
Code Editor	VS Code with the Local Lua Debugger extension, or ZeroBrane Studio (Lua-native IDE)
RAM	Minimum 512 MB (2 GB+ recommended)
GPU	Any GPU with OpenGL 2.1+ support
Screen Resolution	Minimum 300x600 pixels (game window is 300x600 by default)
Optional	Git for version control; LuaRocks for Lua package management

4. Installation & Setup Instructions
4.1 Install LOVE2D
Windows
1.	Go to https://love2d.org and download the Windows installer (.exe or .zip).
2.	Run the installer or extract the ZIP to a folder (e.g., C:\love2d\).
3.	Add the LOVE2D folder to your system PATH environment variable.
4.	Verify installation by opening a terminal and running:
love --version
# Expected output: LOVE 11.5.0 (Mysterious Mysteries)

macOS
5.	Download the macOS .dmg from https://love2d.org.
6.	Open the .dmg and drag LOVE.app to your Applications folder.
7.	Add a shell alias for convenience (add to ~/.zshrc or ~/.bash_profile):
alias love="/Applications/love.app/Contents/MacOS/love"
8.	Reload your shell: source ~/.zshrc

Linux (Ubuntu/Debian)
# Add the LOVE2D PPA and install
sudo add-apt-repository ppa:bartbes/love-stable
sudo apt-get update
sudo apt-get install love

# Verify
love --version

4.2 Project Setup
9.	Create a project folder:
mkdir tetris-lua && cd tetris-lua
10.	Save the game code as main.lua inside the folder.
11.	Pull code from the repository. https://github.com/toshenyx/tetris
12.	Run the game:
# From inside the project folder:
love .

# Or pass the folder path directly:
love /path/to/tetris-lua

4.3 VS Code Setup (Recommended)
13.	Install the Lua extension by sumneko: open VS Code, go to Extensions, search 'Lua'.
14.	Install the Local Lua Debugger extension for debugging support.
15.	Create .vscode/launch.json with:
{
  "version": "0.2.0",
  "configurations": [{
    "type": "lua-local",
    "request": "launch",
    "name": "Run LOVE2D",
    "program": { "command": "love" },
    "args": ["."]
  }]
}

5. Code Walkthrough & Minimal Working Example
5.1 What the Code Does
The code implements a complete Tetris game. A 10-column by 20-row grid represents the playing field. Tetromino pieces spawn at the top center and fall automatically. Players move pieces left/right, rotate them, and accelerate their fall. When a row is fully filled, it is cleared and the score increases by 10 points. The game ends when a new piece collides immediately upon spawning.

5.2 File Structure
File / Variable	Description
main.lua	Single-file entry point — contains all game logic
grid[][]	2D table (rows x cols) representing the locked cells
tetrominoes[]	Table of 7 tetromino shape definitions (I, O, T, S, Z, J, L)
currentPiece	Active falling piece: {shape, x, y}
nextPiece	The upcoming piece (spawned on lock)
score	Player score, incremented by 10 per cleared line
timer / speed	Controls automatic fall timing (default: 0.5 seconds/step)

5.3 Key Functions Explained
initGrid()
Initialises the game grid as a 2D Lua table with all cells set to 0 (empty). Called once at startup and again on restart.
function initGrid()
    for y = 1, rows do       -- iterate 20 rows
        grid[y] = {}
        for x = 1, cols do   -- iterate 10 cols
            grid[y][x] = 0   -- 0 = empty cell
        end
    end
end

newPiece()
Selects a random tetromino shape and returns a piece table with spawn position (horizontally centred, at the top).
function newPiece()
    local shape = tetrominoes[math.random(#tetrominoes)]
    return {
        shape = shape,
        x = math.floor(cols / 2) - 1,  -- spawn near centre
        y = 0                           -- spawn above visible grid
    }
end

checkCollision(piece, offsetX, offsetY)
Iterates every cell of the piece shape. If a non-zero cell would land outside the grid bounds or on top of a locked cell, returns true (collision detected). The offset parameters allow testing hypothetical moves without applying them.
function checkCollision(piece, offsetX, offsetY)
    for y, row in ipairs(piece.shape) do
        for x, cell in ipairs(row) do
            if cell ~= 0 then
                local newX = piece.x + x + offsetX
                local newY = piece.y + y + offsetY
                -- Out of bounds or occupied cell = collision
                if newX < 1 or newX > cols or newY > rows
                   or (grid[newY] and grid[newY][newX] ~= 0) then
                    return true
                end
            end
        end
    end
    return false
end

lockPiece()
Writes the current piece into the grid, calls clearLines(), then promotes nextPiece to currentPiece and generates a new nextPiece. If the newly active piece immediately collides, the game is over.

clearLines()
Scans rows from bottom to top. A row is "full" when all 10 cells are non-zero. Full rows are removed via table.remove() and an empty row is inserted at row 1 (top). Each cleared line adds 10 to the score.

rotatePiece()
Performs a 90-degree clockwise rotation by transposing and reversing the shape matrix. If the rotated shape would collide, the old shape is restored (no rotation occurs).

love.update(dt)
Called by LOVE2D every frame. Accumulates elapsed time in timer. When timer exceeds speed (0.5 s), the piece attempts to fall one row. If it cannot, lockPiece() is called.

love.draw()
Renders the grid (grey outlines + white filled cells for locked blocks), the current falling piece (red), the score, and a Game Over message when applicable.

love.keypressed(key)
Handles keyboard input: arrow Left/Right for horizontal movement, Down for soft drop, Up for rotation, and R for restart.

5.4 Expected Output
When run with love ., a 300x600 pixel window opens. A tetromino piece spawns at the top and falls every 0.5 seconds. The score is displayed in the top-left corner. When the stack reaches the top, "Game Over! Press R to Restart" appears centred on screen.

6. AI Prompt Journal
The following table documents AI prompts used during development and documentation of this project.

Prompt Used	Summary & Evaluation
Explain how to implement collision detection for a Tetris grid in Lua	The AI explained the offset-based collision check pattern, including boundary checks and grid lookups. Very helpful — directly informed the checkCollision() implementation.
How do I rotate a 2D matrix 90 degrees clockwise in Lua?	The AI provided the transpose-then-reverse algorithm. Highly useful — this is exactly the pattern used in rotatePiece().
Give me a step-by-step guide to initialize a LOVE2D project	The AI walked through the love.load / love.update / love.draw callback structure and window setup. Helpful for beginners unfamiliar with the LOVE2D lifecycle.
How do I clear completed lines in a Tetris grid without shifting incorrectly?	The AI recommended iterating from the bottom up using table.remove() and table.insert() to avoid index shifts mid-loop. This directly maps to the clearLines() implementation.
Why does my Tetris piece go out of bounds on the left side?	The AI identified that the x offset calculation can produce newX < 1 and recommended adding the boundary check before the grid lookup. Resolved the bug in checkCollision().

7. Common Issues & Fixes
Issue 1: "attempt to index a nil value (global 'grid')"
Cause: love.load() was not called before love.update() or love.draw(), or initGrid() was not invoked at startup.
Fix: Ensure love.load() calls initGrid() as its first line, and that all global state (currentPiece, nextPiece) is initialised before the update loop runs.
function love.load()
    initGrid()          -- must be first
    currentPiece = newPiece()
    nextPiece = newPiece()
end

Issue 2: Piece Goes Through the Floor
Cause: The collision check uses newY > rows but does not guard against newY being 0 or negative (above the grid), causing a nil index on grid[newY].
Fix: The existing guard (grid[newY] and ...) handles nil safely, but ensure newY > rows is the sole bottom-boundary check. If pieces still clip, verify that y starts at 0 (above visible grid) and the shape offset y starts at 1.

Issue 3: Game Crashes on Rotation Near Walls
Cause: The rotated shape extends outside the left or right boundary and checkCollision() returns true, but the old shape is not properly restored.
Fix: Always save the old shape before rotating and restore it on collision:
local oldShape = currentPiece.shape
currentPiece.shape = newShape
if checkCollision(currentPiece, 0, 0) then
    currentPiece.shape = oldShape  -- revert
end

Issue 4: Score Counts Extra Lines
Cause: The clearLines() loop iterates from rows to 1 but after removing a row the loop counter decrements even though the same index should be re-checked (since a new row has shifted down).
Fix: Add a y = y + 1 compensation after removing a row, or restructure the loop to re-check the same index:
local y = rows
while y >= 1 do
    if rowIsFull(y) then
        table.remove(grid, y)
        table.insert(grid, 1, emptyRow())
        score = score + 10
        -- do NOT decrement y; recheck same position
    else
        y = y - 1
    end
end

Issue 5: LOVE2D Window Does Not Open on macOS
Cause: macOS Gatekeeper blocks unsigned apps. Fix: Right-click LOVE.app in Finder and choose Open, then confirm the security prompt. Alternatively, run:
xattr -cr /Applications/love.app

Issue 6: "love: command not found" on macOS/Linux
Cause: The LOVE2D binary is not on the system PATH.
Fix for macOS: Add the alias to your shell profile: alias love="/Applications/love.app/Contents/MacOS/love"
Fix for Linux: Install via the PPA (see Section 4) or add the binary location to ~/.bashrc.

Helpful Resources for Debugging
•	LOVE2D Community Forums: https://love2d.org/forums/
•	Lua 5.4 Reference Manual: https://www.lua.org/manual/5.4/
•	StackOverflow tag [lua]: https://stackoverflow.com/questions/tagged/lua
•	GitHub issues for LOVE2D: https://github.com/love2d/love/issues

8. References
Official Documentation
•	LOVE2D Official Docs: https://love2d.org/wiki/Main_Page
•	LOVE2D API Reference: https://love2d.org/wiki/love
•	Lua 5.4 Reference Manual: https://www.lua.org/manual/5.4/
•	Lua Getting Started Guide: https://www.lua.org/start.html

Video Tutorials
•	"LOVE2D Tutorial for Beginners" — YouTube, freeCodeCamp.org
•	"Make Tetris in Lua/LOVE2D" — YouTube, various game dev channels (search: love2d tetris tutorial)
•	"Lua in 100 Seconds" — YouTube, Fireship



Helpful Blog Posts & Articles
•	Game Programming Patterns (free online book): https://gameprogrammingpatterns.com — covers game loops, state management, and component patterns applicable to this project.
•	"How Tetris Was Made" — The Tetris Company history: useful for understanding the original design decisions.
•	"Rotating Tetris Pieces" — SRS (Super Rotation System) specification for advanced wall-kick logic: https://tetris.wiki/SRS

Community & Support
•	LOVE2D Discord Server: discord.gg/MHtXaxQ
•	Lua-l Mailing List: http://www.lua.org/lua-l.html
•	Reddit r/love2d: https://www.reddit.com/r/love2d/
•	Reddit r/lua: https://www.reddit.com/r/lua/


