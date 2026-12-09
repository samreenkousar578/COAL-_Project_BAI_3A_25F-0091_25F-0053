# Super Mario Engine

A 16-bit side-scrolling platform game written in x86 Assembly (NASM) and run in DOSBox.
Course: EL2003 Computer Organization and Assembly Language, Fall 2026
Section: BAI 3A | Lab Instructor: Hasan Sami

## Team
| Name | Roll No | Modules |
|---|---|---|
| Samreen Kousar | 25F-0091 | 1 to 8: skeleton, video, level map, sprites, frame buffer, camera, keyboard and timer interrupts |
| Nayab Munawar | 25F-0053 | 9 to 15: physics, collision, enemies, blocks and items, score and HUD, game states, restart and exit |

## Project structure
| File | Contents |
|---|---|
| `src/mario.asm` | Entry point, constants, variables, main game loop; includes all other files |
| `src/video.asm` | Mode 13h, PutPixel, FillRect, frame buffer flip |
| `src/level.asm` | Level map, tile drawing, ResetMap |
| `src/sprites.asm` | Sprite bitmaps, DrawSprite16, DrawMario, DrawEnemies |
| `src/camera.asm` | Scrolling |
| `src/input.asm` | Keyboard (INT 09h) and timer (INT 08h) handlers |
| `src/physics.asm` | Mario movement, gravity, jump, tile collision |
| `src/collide.asm` | Enemy collision, stomp, flag pole |
| `src/enemies.asm` | Goomba and Koopa table and movement |
| `src/items.asm` | Blocks, coins, AddScore (32-bit) |
| `src/ui.asm` | HUD and state banners |
| `src/states.asm`, `src/polish.asm` | Title, win, game over, pause, time bonus |
| `src/sounds.asm` | PC speaker sound effects |

## Build
Run from the repository root (Windows):

    tools\nasm.exe -f bin src\mario.asm -i src\ -o MARIO.COM

`src/mario.asm` includes all other files in `src`, so only this file is assembled.

## Run
In DOSBox:

    mount c "c:\Users\lenovo\Desktop\project\COAL-_Project_BAI_3A_25F-0091_25F-0053"
    c:
    MARIO.COM

## Controls
| Key | Action |
|---|---|
| Left / Right arrow | Move |
| Left Shift | Run |
| Space | Jump (hold for higher) |
| P | Pause / resume |
| Enter | Start, and restart on end screens |
| Esc | Exit to DOS |

## Memory choices
The program is one 64 KB .COM segment. The 64,000 byte off-screen frame buffer lives in a second segment, the free segment above the program: at start `fb_seg = CS + 1000h`. All drawing goes into it and it is copied to video memory (segment 0A000h) with REP MOVSW once per frame. The level map has an original copy and a working copy; ResetMap copies the original back with REP MOVSB.

## Game states
- TITLE: shows the title banner; Enter starts the game.
- PLAYING: per-frame loop (wait for tick, keys, Mario, enemies, collisions, flag, clock and HUD, draw, flip).
- PAUSED: P toggles; updates and clock are frozen and PAUSED is shown.
- WIN: entered when the flag pole is touched; flag points and time bonus are added; Enter restarts.
- GAMEOVER: entered when the last life is lost; Enter starts a new game with score 0 and 3 lives.
- Esc exits to DOS, after restoring the keyboard and timer vectors.

## Bonus features
- Sound effects through the PC speaker (jump, coin, stomp, power-up, hurt, win).

## Deviations and known limitations
- After losing a life only Mario is reset; map, enemies and clock are not restored.
- A stomped Koopa is removed (no shell, no kick +400, no shell kill +500).
- No moving mushroom: Mario becomes Super when the mushroom block is hit.
- Flag pole always gives 2000 points (no height zones).
- No title menu, and no separate dying, life-lost and level-complete screens; Esc exits to DOS.
- HUD shows only the low word of the score (wrong above 65,535); the clock counter exists in two places.
