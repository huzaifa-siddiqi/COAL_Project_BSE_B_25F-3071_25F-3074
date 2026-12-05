# Super Mario Engine

BSE(3B) · Muhammad Huzaifa Siddiqi (25F-3071) and Fasih Sideeq (25F-3074)

A 16-bit NASM platform game for DOSBox. The player crosses a scrolling level, collects coins and power-ups, and reaches the flag before time runs out.

## Build and run

Place the repository files and both module folders together in a folder, for example C:\COALGAME. In DOSBox 0.74-3 enter:

    mount c C:\COALGAME
    mount d C:\Assembly
    c:
    set path=d:\
    build
    mario

BUILD.BAT runs NASM on MARIO.ASM and writes MARIO.COM. On a machine with a native Windows NASM on PATH, run BUILD.BAT from the extracted folder, then mount that folder in DOSBox. MARIO.ASM includes 15 modules. Assemble it from the repository root with both member folders present.

## Controls

Arrows left/right move; left Shift runs; Space jumps (hold for more height). Up/down select the title option; Enter confirms or returns from an ending. P pauses or resumes. Esc in play/pause returns to title. Esc at title exits. Hold F3 at the title to display palette samples and sprites clipped at the corners.

## Program layout

DOS resizes the COM memory block after setting its internal stack, then allocates 4000 paragraphs (64000 bytes) for drawing. ES points to that frame buffer. REP STOSW clears it and REP MOVSW copies it to A000h. Tile lookups and resets use a separate original and working map. A set bit in the key scan code distinguishes release from press. INT 09h and the chained INT 1Ch hook are restored at exit. The default timer frequency stays unchanged. The game is 16-bit real-mode x86 for DOSBox. Like the classroom examples, it uses PUSHA and multi-bit shifts.

The title opens playing or exits. Playing can pause, return to title, enter the death animation or start the flag sequence. Death leads to Life Lost or Game Over. Life Lost resets the level. The flag sequence leads to Level Complete. Enter on either ending returns to title.

## Class routines and adaptations

The class patterns for BIOS mode selection, key release masking, keyboard acknowledgement, shifts for y × 320, sprite digit transparency, and the full-screen word copy are used here. Movement uses whole coordinates plus fraction bytes. Classroom register inputs are replaced by stack arguments where the manual requires them. Tile collisions read the working map, which permits the level to scroll and blocks to change. Frame timing uses the BIOS timer hook in place of the classroom retrace wait.

## Suggested module ownership

Huzaifa: 1–6, 9 and 10 (build, graphics, maps, scrolling, movement and collisions).
Fasih: 7, 8 and 11–15 (interrupts, enemies, items, scoring, screens, reset and exit).
Both: integration, live tests, report and viva. Use individual GitHub accounts and write the final contribution lines from actual work.

## Choices and limitations

One 64 × 12 level, two pipe heights, two mushroom slots and six enemy records. No optional sound, second level or save file. The map uses readable character codes. Normal BIOS timing is about 18.2 frames per second, so Mario's movement constants are tuned for that rate. Super Mario uses the same three mirrored poses stretched vertically to 32 pixels. Enemies use simple horizontal steps and integer falling speed. The last 8 screen rows stay black in gameplay. Physical key combinations, level reachability and visual timing require a live run.

## Module files

- HUZAIFA/M01.ASM — CORE
- HUZAIFA/M02.ASM — VIDEO
- HUZAIFA/M03.ASM — MAP
- HUZAIFA/M04.ASM — SPRITES
- HUZAIFA/M05.ASM — BUFFER
- HUZAIFA/M06.ASM — CAMERA
- FASIH/M07.ASM — KEYS
- FASIH/M08.ASM — TIMER
- HUZAIFA/M09.ASM — PLAYER
- HUZAIFA/M10.ASM — COLLIDE
- FASIH/M11.ASM — ENEMIES
- FASIH/M12.ASM — ITEMS
- FASIH/M13.ASM — HUD
- FASIH/M14.ASM — STATES
- FASIH/M15.ASM — RESET
