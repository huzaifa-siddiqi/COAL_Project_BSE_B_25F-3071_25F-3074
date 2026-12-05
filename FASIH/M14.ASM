; Module 14 - STATES

authorOne db 'MUHAMMAD HUZAIFA SIDDIQI 25F-3071',0
authorTwo db 'FASIH SIDEEQ       25F-3074',0
bonusText db 'TIME BONUS',0
bonusValue dw 0

titleText  db 'SUPER MARIO ENGINE',0
startText  db 'START GAME',0
exitText   db 'EXIT',0
arrowText  db '>',0
moveText   db 'ARROWS MOVE   SHIFT RUN   SPACE JUMP',0
menuText   db 'UP / DOWN SELECT     ENTER CONFIRMS',0
pauseText  db 'PAUSED',0
resumeText db 'P TO RESUME   ESC FOR TITLE',0
lostText   db 'LIFE LOST',0
worldText  db 'WORLD 1-1',0
winText    db 'LEVEL COMPLETE',0
overText   db 'GAME OVER',0
backText   db 'PRESS ENTER FOR TITLE',0
scoreText  db 'SCORE',0
coinsText  db 'COINS',0
timeText   db 'TIME',0
livesText  db 'LIVES',0
timesText db 'x',0
worldLabel db 'WORLD',0
hudWorld   db '1-1',0
question   db '?',0
digits     times 8 db 0

mainLoop:
    ; Process one simulation step per BIOS tick, including ticks
    ; that arrive while drawing the previous frame.
    mov ax, [ticks]
    cmp ax, [lastTick]
    jne near .next
    hlt
    jmp mainLoop
.next:
    inc word [lastTick]

    ; Take the press events and clear their interrupt-side copy.
    cli
    mov bx, 127
.copyKeys:
    mov al, [pressed+bx]
    mov [framePress+bx], al
    mov byte [pressed+bx], 0
    dec bx
    jns near .copyKeys
    sti

    mov bx, [state]
    shl bx, 1
    call [stateTable+bx]
    cmp word [state], EXIT_GAME
    je near cleanExit
    call present
    jmp mainLoop

; drawScene: clear, draw world, actors, Mario and HUD, in that order.
drawScene:
    pusha
    call clearBuffer
    call drawMap

    ; Castle door at the end of the level.
    mov bx, 968
    sub bx, [camera]
    BOX bx, 112, 42, 48, 8
    add bx, 14
    BOX bx, 136, 14, 24, 0

    mov si, actors
.actor:
    cmp si, actorsEnd
    jae near .hero
    cmp byte [si+KIND], 0
    je near .next
    mov bx, [si+POS_X]
    sub bx, [camera]
    cmp bx, -16
    jle near .next
    cmp bx, 320
    jge near .next
    mov dx, [si+POS_Y]
    mov di, goomArt
    mov cx, 6
    cmp byte [si+ACTION], FLAT
    jne near .koopa
    mov di, flatArt
    jmp .paint
.koopa:
    cmp byte [si+KIND], KOOPA
    jne near .mushroom
    mov di, koopaArt
    mov cx, 10
    cmp byte [si+ACTION], WALKING
    je near .paint
    mov di, shellArt
    jmp .paint
.mushroom:
    cmp byte [si+KIND], MUSHROOM
    jne near .paint
    mov di, shroomArt
    mov cx, 13
.paint:
    xor ax, ax
    cmp word [si+DIRECTION], 0
    jge near .actorSprite
    inc ax
.actorSprite:
    SPRITE bx, dx, di, cx, 2, ax
.next:
    add si, RECORD_SIZE
    jmp .actor
.hero:
    cmp word [state], WINNING
    jne near .blink
    cmp word [stateTicks], 18
    jae near .hud
.blink:
    cmp word [immune], 0
    je near .position
    test word [lastTick], 1
    jnz near .hud
.position:
    mov bx, [heroX]
    sub bx, [camera]
    call heroHeight
    mov dx, [feetY]
    sub dx, ax
    mov cx, ax
    shr cx, 3
    mov di, standArt
    cmp word [state], DYING
    je near .jumpPose
    cmp word [grounded], 0
    je near .jumpPose
    cmp word [speedX], 0
    je near .heroSprite
    mov di, runArt
    jmp .heroSprite
.jumpPose:
    mov di, jumpArt
.heroSprite:
    SPRITE bx, dx, di, 12, cx, [faceLeft]
.hud:
    BOX 0, 192, 320, 8, 0
    call drawHUD
    popa
    ret

; panel: draw the bordered background used by menus and messages.
panel:
    BOX 12, 40, 296, 120, 15
    BOX 14, 42, 292, 116, 1
    ret

; ---------------------- Game states ----------------------

; titleFrame: handle Start/Exit selection and draw the title screen.
titleFrame:
    cmp byte [framePress+ESC_KEY], 0
    jne near .exit
    cmp byte [framePress+UP_KEY], 0
    jne near .toggle
    cmp byte [framePress+DOWN_KEY], 0
    je near .enter
.toggle:
    xor word [menuChoice], 1
.enter:
    cmp byte [framePress+ENTER_KEY], 0
    je near .draw
    cmp word [menuChoice], 0
    jne near .exit
    call newGame
    call drawScene
    ret
.draw:
    call clearBuffer
    cmp byte [keys+3Dh], 0          ; Hold F3 on the title to inspect colours and clipping.
    je near .menu
    push ax
    push bx
    push cx
    xor ax, ax
    xor bx, bx
    mov cx, 16
.swatches:
    BOX bx, 80, 20, 40, ax
    add bx, 20
    inc ax
    dec cx
    jnz near .swatches
    BOX 0, 120, 320, 12, 43
    SPRITE -8, -8, standArt, 12, 2, 0
    SPRITE 312, -8, standArt, 12, 2, 1
    SPRITE -8, 192, standArt, 12, 2, 1
    SPRITE 312, 192, standArt, 12, 2, 0
    pop cx
    pop bx
    pop ax
    ret
.menu:
    call panel
    PRINT 88, 54, titleText
    PRINT 126, 82, startText
    PRINT 126, 100, exitText
    cmp word [menuChoice], 0
    jne near .second
    PRINT 110, 82, arrowText
    jmp .help
.second:
    PRINT 110, 100, arrowText
.help:
    PRINT 20, 120, menuText
    PRINT 28, 134, authorOne
    PRINT 56, 146, authorTwo
    PRINT 16, 174, moveText
    ret
.exit:
    mov word [state], EXIT_GAME
    ret

; playFrame: update game objects, clock, camera and display.
playFrame:
    pusha
    cmp byte [framePress+ESC_KEY], 0
    jne near .title
    cmp byte [framePress+P_KEY], 0
    je near .move
    mov word [state], PAUSED
    call drawScene
    call pauseOverlay
    jmp .done
.move:
    call updateHero
    mov si, actors
.moveActors:
    cmp byte [si+KIND], 0
    je near .nextActor
    push si
    call moveActor
.nextActor:
    add si, RECORD_SIZE
    cmp si, actorsEnd
    jb near .moveActors
    call actorPairs

    mov si, actors
.contacts:
    push si
    call heroContact
    cmp word [state], PLAYING
    jne near .draw
    add si, RECORD_SIZE
    cmp si, actorsEnd
    jb near .contacts

    cmp word [immune], 0
    je near .clock
    dec word [immune]
.clock:
    ; BIOS timer is about 18.2065 Hz. Scale by 1000 so the
    ; countdown does not lose a fraction of a second every second.
    add word [clockPart], 1000
    cmp word [clockPart], 18207
    jb near .pit
    sub word [clockPart], 18207
    dec word [seconds]
    jz near .die
.pit:
    call heroHeight
    add ax, 192
    cmp [feetY], ax
    jge near .die
    call checkMapObjects
    call updateCamera
    jmp .draw
.die:
    call startDeath
.draw:
    call drawScene
    jmp .done
.title:
    mov word [state], TITLE
    mov word [menuChoice], 0
    call clearBuffer
.done:
    popa
    ret

; pauseOverlay: draw the pause instructions over the frozen game.
pauseOverlay:
    BOX 40, 72, 240, 46, 1
    PRINT 136, 80, pauseText
    PRINT 52, 99, resumeText
    ret

; pauseFrame: only P and Esc act while paused.
pauseFrame:
    cmp byte [framePress+ESC_KEY], 0
    je near .resume
    mov word [state], TITLE
    mov word [menuChoice], 0
    ret
.resume:
    cmp byte [framePress+P_KEY], 0
    je near .done
    mov word [state], PLAYING
    call drawScene
.done:
    ret
