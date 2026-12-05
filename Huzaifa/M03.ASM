; Module 3 - MAP

; Map characters:
; . sky       # ground      B brick       ? coin block
; M mushroom block          E empty block  P pipe
; S stair/base              o free coin    F flag

originalMap:
    db '................................................................'
    db '................................................................'
    db '.........................................................F......'
    db '.........................................................F......'
    db '.........................................................F......'
    db '.....................................................o...F......'
    db '....M.?BBB............?.M...............BBB..?........S..F......'
    db '...............................P.....................SS..F......'
    db '...o......o..P.o.oo..o.....o...P..o..ooo......o..o..SSS..F......'
    db '.............P.................P...................SSSS..S......'
    db '#################..##################...########################'
    db '#################..##################...########################'

workingMap times COLS * ROWS db 0

; resetLevel: restore map, actors, Mario, camera and clock.
; Score, coins and lives belong to the current game and are kept.
resetMap:
    pusha
    push es
    push ds
    pop es
    cld
    mov si, originalMap
    mov di, workingMap
    mov cx, COLS * ROWS
    rep movsb
    pop es
    popa
    ret

; getTile(x,y): AX = tile character, BX = working-map address.
; Outside the map returns sky and BX = 0.
getTile:
    push bp
    mov bp, sp
    mov bx, [bp+4]
    mov ax, [bp+6]
    cmp bx, WORLD_W
    jae near .outside
    cmp ax, ROWS*16
    jae near .outside
    shr bx, 4
    shr ax, 4
    shl ax, 6                      ; 64 columns
    add bx, ax
    add bx, workingMap
    xor ax, ax
    mov al, [bx]
    jmp .done
.outside:
    xor bx, bx
    mov ax, '.'
.done:
    pop bp
    ret 4

; drawTile(x,y,code): draw one visible level tile.
drawTile:
    push bp
    mov bp, sp
    pusha
    mov bx, [bp+4]
    mov dx, [bp+6]
    mov ax, [bp+8]
    cmp al, '.'
    je near .done
    cmp al, 'o'
    jne near .flag
    SPRITE bx, dx, coinArt, 14, 2, 0
    jmp .done
.flag:
    cmp al, 'F'
    jne near .pipe
    BOX bx, dx, 3, 16, 7
    cmp dx, 32
    jne near .done
    add bx, 3
    BOX bx, dx, 12, 8, 12
    jmp .done
.pipe:
    cmp al, 'P'
    jne near .ground
    BOX bx, dx, 16, 16, 2
    add bx, 3
    BOX bx, dx, 3, 16, 10
    jmp .done
.ground:
    cmp al, '#'
    jne near .block
    BOX bx, dx, 16, 16, 6
    BOX bx, dx, 16, 2, 2
    jmp .done
.block:
    mov cx, 6
    cmp al, 'S'
    jne near .question
    mov cx, 8
.question:
    cmp al, '?'
    je near .gold
    cmp al, 'M'
    jne near .paint
.gold:
    mov cx, 14
.paint:
    BOX bx, dx, 16, 16, 0
    inc bx
    inc dx
    BOX bx, dx, 14, 14, cx
    cmp cx, 14
    jne near .brick
    add bx, 3
    add dx, 3
    PRINT bx, dx, question
    jmp .done
.brick:
    cmp al, 'B'
    jne near .done
    add dx, 6
    BOX bx, dx, 14, 1, 0
.done:
    popa
    pop bp
    ret 6

; drawMap: draw 20 columns plus one partial column for scrolling.
drawMap:
    pusha
    mov di, [camera]
    shr di, 4
    mov bx, [camera]
    and bx, 15
    neg bx
.column:
    cmp bx, SCREEN_W
    jge near .done
    cmp di, COLS
    jae near .done
    mov si, di
    xor dx, dx
    mov cx, ROWS
.row:
    xor ax, ax
    mov al, [workingMap+si]
    push ax
    push dx
    push bx
    call drawTile
    add dx, 16
    add si, COLS
    dec cx
    jnz near .row
    inc di
    add bx, 16
    jmp .column
.done:
    popa
    ret
