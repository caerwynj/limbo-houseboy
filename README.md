# limbo-houseboy

Limbo UI and games adapted for the **HouseBoy** (Raspberry Pi Pico W Game Boy-style Inferno OS terminal: 220×176 landscape `CMAP8` LCD via `/dev/draw` + 8 buttons via `/dev/keyboard`, served over `rcpu`).

## Contents
- `hbmenu.b` — Standalone Limbo Tk launcher menu (`Games >`, `System Info`, `Date & Time`, `Button Tester`, `Cycle Theme`, `Quit`)
- `games/housequest.b` — Legend of Zelda-style 2D house floorplan dungeon explorer with 9P-ready home automation device hooks
- `games/tetris.b` — Tetris (adapted from Inferno `/appl/wm/tetris.b`)
- `games/snake.b` — Snake (adapted from Inferno `/appl/wm/snake.b`)
- `games/sweeper.b` — Minesweeper (adapted from Inferno `/appl/wm/sweeper.b`)

## Controls
- **Menu**: `Up`/`Down` move, `A`/`Start` select, `B`/`Left` back, `Left`/`Right` change theme
- **All games**: **`Select`** exits the game and returns to `hbmenu`
  - **HouseQuest**: D-pad walk room-to-room, `A` interact/toggle smart device, `B` swing sword, `Start` toggle full house map
  - **Tetris**: `Left`/`Right` move, `Down` soft drop, `Up` hard drop, `A`/`B` rotate CW/CCW, `Start` pause/restart
  - **Snake**: `Up`/`Down`/`Left`/`Right` steer, `Start` pause/restart
  - **Sweeper**: `Up`/`Down`/`Left`/`Right` move cursor, `A` dig, `B` flag, `Start` new game

## Build & Install
Compiles into `~/inferno64/dis/hbmenu.dis` and `~/inferno64/dis/houseboy/{tetris,snake,sweeper}.dis`:

```sh
/home/caerwyn/inferno64/Linux/arm64/bin/mk install
```
