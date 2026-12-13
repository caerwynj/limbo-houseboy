# limbo-houseboy

Limbo UI, games, and utilities adapted for the **HouseBoy** (Raspberry Pi Pico W Game Boy-style Inferno OS terminal: 220×176 landscape `CMAP8` LCD via `/dev/draw` + 8 buttons via `/dev/keyboard`, served over `rcpu`).

## Contents
- `hbmenu.b` & `hbgame.m` — Pure-`Draw` launcher menu (`Games >`, `HAL 9000`, `Clock`, `Stopwatch`, `System Info`, `Button Tester`, `Cycle Theme`, `Quit`) sharing one `*default*` font, one 24-color `CMAP8` palette, and one persistent `/dev/keyboard` reader across all apps
- `games/hal.b` — HAL 9000 voice assistant prompt menu (`Network Status`, `Current Weather`, `Date & Time`, `System Status`, `Daily Briefing`, `Pod Bay Doors`) that imports an audio Pico W's 9P namespace (`tcp!127.0.0.1!17012`), queries `/home/caerwyn/.local/bin/hal-ask`, displays the reply on HouseBoy, and streams HAL 9000 Piper TTS (`22050 Hz` mono) to `/n/remote/audio`
- `games/housequest.b` — Legend of Zelda-style 2D house floorplan dungeon explorer with 9P-ready home automation device hooks
- `games/tetris.b` — Tetris (adapted from Inferno `/appl/wm/tetris.b`)
- `games/snake.b` — Snake (adapted from Inferno `/appl/wm/snake.b`)
- `games/sweeper.b` — Minesweeper (adapted from Inferno `/appl/wm/sweeper.b`)
- `games/reversi.b` — Reversi / Othello with minimax AI & 2P mode (adapted from Inferno `/appl/wm/reversi.b`)
- `games/c4.b` — Connect 4 with alpha-beta AI & 2P mode (adapted from Inferno `/appl/wm/c4.b`)
- `games/clock.b` — Analog + 7-segment digital clock (adapted from Inferno `/appl/wm/clock.b`)
- `games/stopwatch.b` — Drift-free stopwatch with 7-segment display and 3 split/lap slots (adapted from Inferno `/appl/wm/stopwatch.b`)

## Controls
- **Menu**: `Up`/`Down` move (scrolls automatically), `A`/`Start` select, `B`/`Left` back, `Left`/`Right` change theme
- **All games & apps**: **`Select`** exits and returns to `hbmenu`
  - **HouseQuest**: D-pad walk room-to-room, `A` interact/toggle smart device, `B` swing sword, `Start` toggle full house map
  - **Tetris**: `Left`/`Right` move, `Down` soft drop, `Up` hard drop, `A`/`B` rotate CW/CCW, `Start` pause/restart
  - **Snake**: D-pad steer, `Start` pause/restart
  - **Sweeper**: D-pad move cursor, `A` dig, `B` flag, `Start` new game
  - **Reversi**: D-pad move cursor, `A` place piece, `B` cycle mode (`Lv2`/`Lv4`/`Lv5`/`2P`), `Start` new game
  - **Connect 4**: `Left`/`Right` pick column, `A`/`Down` drop disc, `B` cycle mode (`Lv4`/`Lv6`/`Lv7`/`2P`), `Start` new game
  - **Clock**: `A` toggle 12h/24h, `B`/`Start` toggle Analog+Digital / Big Digital view
  - **Stopwatch**: `A`/`Start` start/stop, `B` record split (`Time 1`–`3`), `Up`/`Down` choose split slot, `Left` reset

## Build & Install
Compiles into `~/inferno64/dis/hbmenu.dis` and `~/inferno64/dis/houseboy/*.dis`:

```sh
/home/caerwyn/inferno64/Linux/arm64/bin/mk install
```
