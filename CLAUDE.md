# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Tetris in vanilla JavaScript with HTML5 Canvas and CSS (`index.html`, `style.css`, `game.js`). No dependencies, `package.json`, bundler or transpiler; keep it that way unless asked. UI strings, code comments and `README.md` are in Spanish (the HUD labels `SCORE`/`LINES`/`LEVEL`/`NEXT` are in English).

## Commands

There is no build step, linter or test suite. Verify changes by playing the game in a browser.

```powershell
start index.html              # open directly
python -m http.server 8000    # or serve it at http://localhost:8000
npx serve .                   # Node alternative
node --check game.js          # syntax check only (needs Node)
```

## Architecture

`game.js` is a classic script (not a module) that grabs DOM elements by id at load time and calls `init()` at the end. All game state lives in module-level `let` variables, which `init()` resets; the restart button calls `init()` again, so any new state must be reset there.

- **One color index everywhere.** A piece type (1–7) is its index into `PIECES` and `COLORS`, is also the non-zero value inside its shape matrix, and is what `merge()` writes into `board`. `0` means empty. Adding or changing a piece means keeping all of these aligned, plus the hardcoded `7` in `randomPiece()`.
- **Collision is the single gatekeeper.** Movement, rotation (`tryRotate`, with column wall kicks only), gravity, `ghostY()` and game-over detection in `spawn()` all go through `collide(shape, x, y)`. It allows cells above the board (`ny < 0`).
- **Lock sequence:** `lockPiece()` → `merge()` → `clearLines()` → `spawn()`, which may call `endGame()`. It is reached from three places: gravity in `loop()`, `softDrop()` and `hardDrop()`.
- **Loop control:** `loop()` draws the board and schedules the next frame itself; `togglePause()`, `endGame()` and `init()` stop or restart it through `animId`. The next-piece canvas is redrawn only by `spawn()`.
- **HUD** is not redrawn per frame: call `updateHUD()` after changing `score`, `lines` or `level`.
- **Overlay** (`#overlay`) is shared by pause and game over; visibility is toggled with the `hidden` class.

## Changing board dimensions

`COLS`, `ROWS` and `BLOCK` must match the `width`/`height` of `<canvas id="board">` in `index.html` (`COLS × BLOCK` by `ROWS × BLOCK`). The preview canvas assumes a 4×4 grid of 30px cells (`drawNext()`, 120×120).

Controls are documented in both the `index.html` side panel and `README.md`; update both when keys change.
