; Module 15 - RESET

cleanExit:
    push ds
    lds dx, [oldKeyboard]
    mov ax, 2509h
    int 21h
    pop ds

    push ds
    lds dx, [oldTimer]
    mov ax, 251Ch
    int 21h
    pop ds

    mov ax, 0003h
    int 10h
    mov es, [bufferSeg]
    mov ah, 49h
    int 21h
    mov ax, 4C00h
    int 21h

; ---------------------- Map and score ----------------------

; newGame: clear game totals before resetting the level. All registers preserved.
newGame:
    mov word [scoreLow], 0
    mov word [scoreHigh], 0
    mov word [coins], 0
    mov word [lives], 3
    jmp resetLevel

; resetLevel: restore actors, clock and player state. All registers preserved.
resetLevel:
    call resetMap
    pusha
    push es
    push ds
    pop es
    mov si, originalActors
    mov di, actors
    mov cx, ACTOR_COUNT * RECORD_SIZE
    rep movsb
    pop es

    xor ax, ax
    mov [camera], ax
    mov [speedX], ax
    mov [speedY], ax
    mov [xFraction], al
    mov [yFraction], al
    mov [immune], ax
    mov [chain], ax
    mov [faceLeft], ax
    mov [clockPart], ax
    mov word [heroX], 32
    mov word [feetY], 160
    mov word [oldFeet], 160
    mov word [grounded], 1
    mov word [hp], 1
    mov word [seconds], 300
    mov word [state], PLAYING
    popa
    ret

; startDeath: enter the timed death animation. Pit deaths skip the hop.
startDeath:
    push ax
    mov word [state], DYING
    mov word [stateTicks], 0
    mov word [speedY], -10
    call heroHeight
    add ax, 192
    cmp [feetY], ax
    jl near .done
    mov word [speedY], 2
.done:
    mov word [hp], 0
    pop ax
    ret

; deathFrame: animate the fall, then deduct exactly one life.
deathFrame:
    push ax
    inc word [stateTicks]
    mov ax, [speedY]
    add [feetY], ax
    inc word [speedY]
    call drawScene
    cmp word [stateTicks], 28
    jb near .done
    dec word [lives]
    mov word [stateTicks], 0
    mov word [state], GAME_OVER
    cmp word [lives], 0
    je near .done
    mov word [state], LIFE_LOST
.done:
    pop ax
    ret

; lostFrame: show remaining lives for about two seconds, then reset.
lostFrame:
    call clearBuffer
    call panel
    PRINT 124, 62, lostText
    PRINT 124, 81, worldText
    SPRITE 111, 102, standArt, 12, 2, 0
    PRINT 136, 106, livesText
    NUMBER 184, 106, [lives], 0, 2
    inc word [stateTicks]
    cmp word [stateTicks], 36
    jb near .done
    call resetLevel
.done:
    ret

; winFrame: slide to the base, disappear, then add the time bonus.
winFrame:
    pusha
    inc word [stateTicks]
    cmp word [stateTicks], 18
    ja near .draw
    mov ax, 144
    sub ax, [feetY]
    jle near .draw
    ; Cover the remaining distance in the remaining slide frames.
    mov cx, 19
    sub cx, [stateTicks]
    add ax, cx
    dec ax
    xor dx, dx
    div cx
    add [feetY], ax
.draw:
    call drawScene
    cmp word [stateTicks], 36
    jb near .done
    mov ax, [seconds]
    mov bx, 50
    mul bx
    mov [bonusValue], ax
    push ax
    call addScore
    mov word [state], COMPLETE
.done:
    popa
    ret

; completeFrame: show the final score, coins and remaining time.
completeFrame:
    call clearBuffer
    call panel
    PRINT 104, 53, winText
    PRINT 74, 77, scoreText
    NUMBER 154, 77, [scoreLow], [scoreHigh], 6
    PRINT 74, 93, coinsText
    NUMBER 154, 93, [coins], 0, 2
    PRINT 74, 109, timeText
    NUMBER 154, 109, [seconds], 0, 3
    PRINT 42, 122, bonusText
    NUMBER 154, 122, [bonusValue], 0, 5
    PRINT 76, 142, backText
    jmp returnOnEnter

; overFrame: display the final score after the last life.
overFrame:
    call clearBuffer
    call panel
    PRINT 124, 64, overText
    PRINT 91, 93, scoreText
    NUMBER 155, 93, [scoreLow], [scoreHigh], 6
    PRINT 76, 130, backText

; returnOnEnter: common ending-screen input.
returnOnEnter:
    cmp byte [framePress+ENTER_KEY], 0
    je near .done
    mov word [state], TITLE
    mov word [menuChoice], 0
.done:
    ret
