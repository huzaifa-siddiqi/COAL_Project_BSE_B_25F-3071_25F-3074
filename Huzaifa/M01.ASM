; Module 1 - CORE

SCREEN_W    equ 320
SCREEN_H    equ 200
COLS        equ 64
ROWS        equ 12
WORLD_W     equ COLS * 16
CAMERA_MAX  equ WORLD_W - SCREEN_W

TITLE       equ 0
PLAYING     equ 1
PAUSED      equ 2
DYING       equ 3
LIFE_LOST   equ 4
WINNING     equ 5
COMPLETE    equ 6
GAME_OVER   equ 7
EXIT_GAME   equ 8

ESC_KEY     equ 01h
ENTER_KEY   equ 1Ch
P_KEY       equ 19h
SHIFT_KEY   equ 2Ah
SPACE_KEY   equ 39h
UP_KEY      equ 48h
LEFT_KEY    equ 4Bh
RIGHT_KEY   equ 4Dh
DOWN_KEY    equ 50h

; Actor records. Y is the top of a 16 by 16 actor.
KIND        equ 0
ACTION      equ 1
POS_X       equ 2
POS_Y       equ 4
DIRECTION   equ 6
FRACTION    equ 8
WAIT_TIME   equ 10
FALL_SPEED  equ 12
RECORD_SIZE equ 14

GOOMBA      equ 1
KOOPA       equ 2
MUSHROOM    equ 3

WALKING     equ 1
FLAT        equ 2
SHELL       equ 3
SLIDING     equ 4

; These short macros only push parameters and call a procedure.
; The actual operations are written below as regular procedures.

%macro TILE_AT 2
    push %2
    push %1
    call getTile
%endmacro

%macro SOLID_AT 2
    push %2
    push %1
    call solidAt
%endmacro

%macro POINTS 1
    push word %1
    call addScore
%endmacro

%macro BOX 5
    push word %5
    push word %4
    push word %3
    push word %2
    push word %1
    call fillRect
%endmacro

%macro PRINT 3
    push word %3
    push word %2
    push word %1
    call drawText
%endmacro

%macro SPRITE 6
    push word %6                  ; horizontal mirror
    push word %5                  ; vertical scale
    push word %4                  ; colour
    push word %3                  ; bitmap
    push word %2                  ; screen y
    push word %1                  ; screen x
    call drawSprite
%endmacro

; ---------------------- Program data ----------------------

oldKeyboard dw 0, 0
oldTimer    dw 0, 0
fontAddress dw 0, 0
bufferSeg   dw 0
ticks       dw 0
lastTick    dw 0
keys        times 128 db 0
pressed     times 128 db 0
framePress  times 128 db 0

state       dw TITLE
menuChoice  dw 0
stateTicks  dw 0
camera      dw 0

heroX       dw 32
feetY       dw 160
oldFeet     dw 160
xFraction   db 0
yFraction   db 0
speedX      dw 0
speedY      dw 0
grounded    dw 1
faceLeft    dw 0
hp          dw 1
immune      dw 0
chain       dw 0

scoreLow    dw 0
scoreHigh   dw 0
coins       dw 0
lives       dw 3
seconds     dw 300
clockPart   dw 0
flagX       dw 0

chainPoints dw 100,200,400,500,800,1000,2000,4000,5000,8000

stateTable  dw titleFrame, playFrame, pauseFrame, deathFrame
            dw lostFrame, winFrame, completeFrame, overFrame

; ---------------------- Startup and interrupts ----------------------

start:
    push cs
    pop ds
    push cs
    pop es
    cld

    ; Give DOS the unused part of our initial memory block.
    ; Put the stack inside the part that we keep.
    cli
    mov ax, cs
    mov ss, ax
    mov sp, stackTop
    sti
    mov bx, (programEnd - $$ + 100h + 15) / 16
    mov ah, 4Ah
    int 21h
    jc near memoryError

    mov bx, 4000                     ; 4000 paragraphs = 64000 bytes
    mov ah, 48h
    int 21h
    jc near memoryError
    mov [bufferSeg], ax

    mov ax, 0013h
    int 10h

    ; Get the BIOS 8 by 8 font once. Text is drawn into our buffer.
    mov ax, 1130h
    mov bh, 03h
    int 10h
    mov [fontAddress], bp
    mov [fontAddress+2], es

    mov ax, 3509h
    int 21h
    mov [oldKeyboard], bx
    mov [oldKeyboard+2], es
    mov ax, 351Ch
    int 21h
    mov [oldTimer], bx
    mov [oldTimer+2], es

    mov dx, keyboardISR
    mov ax, 2509h
    int 21h
    mov dx, timerISR
    mov ax, 251Ch
    int 21h

    mov es, [bufferSeg]
    mov ax, [ticks]
    mov [lastTick], ax
    jmp mainLoop

memoryError:
    mov ax, 4C01h
    int 21h
