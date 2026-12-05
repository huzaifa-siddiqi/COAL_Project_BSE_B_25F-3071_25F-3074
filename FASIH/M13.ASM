; Module 13 - HUD

; addScore(points): add to the two-word score and cap at 999999.
addScore:
    push bp
    mov bp, sp
    push ax
    mov ax, [bp+4]
    add [scoreLow], ax
    adc word [scoreHigh], 0
    cmp word [scoreHigh], 000Fh
    jb near .done
    ja near .cap
    cmp word [scoreLow], 423Fh
    jbe near .done
.cap:
    mov word [scoreHigh], 000Fh
    mov word [scoreLow], 423Fh
.done:
    pop ax
    pop bp
    ret 2

; extraLife: increment lives, with a maximum of 99.
extraLife:
    cmp word [lives], 99
    jae near .done
    inc word [lives]
.done:
    ret

; drawText(x,y,string): draw BIOS font bits into the frame buffer.
; Only complete, on-screen characters are drawn.
drawText:
    push bp
    mov bp, sp
    pusha
    push ds
    mov si, [bp+8]
    mov dx, [bp+4]
.char:
    xor ax, ax
    lodsb
    test al, al
    jz near .done
    cmp dx, 0
    jl near .advance
    cmp dx, 312
    jg near .done
    mov bx, [bp+6]
    cmp bx, 192
    ja near .done
    mov di, bx
    shl di, 8
    shl bx, 6
    add di, bx
    add di, dx
    shl ax, 3
    push ds
    push si
    lds si, [fontAddress]
    add si, ax
    mov cx, 8
.row:
    lodsb
    mov bl, 8
.bit:
    shl al, 1
    jnc .skip
    mov byte [es:di], 15
.skip:
    inc di
    dec bl
    jnz near .bit
    add di, 312
    dec cx
    jnz near .row
    pop si
    pop ds
.advance:
    add dx, 8
    jmp .char
.done:
    pop ds
    popa
    pop bp
    ret 6

; number(x,y,lowWord,highWord,digitCount): convert a two-word
; unsigned number by division. Push digits, then pop in display order.
number:
    push bp
    mov bp, sp
    pusha
    mov si, [bp+8]
    mov di, [bp+10]
    mov cx, [bp+12]
    mov bx, 10
.divide:
    xor dx, dx
    mov ax, di
    div bx
    mov di, ax
    mov ax, si
    div bx
    mov si, ax
    add dl, '0'
    push dx
    dec cx
    jnz near .divide
    mov cx, [bp+12]
    mov si, digits
.copy:
    pop ax
    mov [si], al
    inc si
    dec cx
    jnz near .copy
    mov byte [si], 0
    PRINT [bp+4], [bp+6], digits
    popa
    pop bp
    ret 10

%macro NUMBER 5
    push word %5
    push word %4
    push word %3
    push word %2
    push word %1
    call number
%endmacro

; drawHUD: fixed labels, padded numbers and two health hearts.
drawHUD:
    BOX 0, 0, 320, 16, 1
    PRINT 2, 0, scoreText
    PRINT 67, 0, coinsText
    PRINT 113, 0, worldLabel
    PRINT 120, 8, hudWorld
    PRINT 159, 0, timeText
    PRINT 205, 0, livesText
    NUMBER 2, 8, [scoreLow], [scoreHigh], 6
    PRINT 67, 8, timesText
    PRINT 205, 8, timesText
    NUMBER 75, 8, [coins], 0, 2
    NUMBER 159, 8, [seconds], 0, 3
    NUMBER 213, 8, [lives], 0, 2
    cmp word [hp], 0
    jne .alive
    SPRITE 272, 0, emptyHeart, 7, 2, 0
    jmp .second
.alive:
    SPRITE 272, 0, heartArt, 12, 2, 0
.second:
    cmp word [hp], 2
    je near .full
    SPRITE 291, 0, emptyHeart, 7, 2, 0
    ret
.full:
    SPRITE 291, 0, heartArt, 12, 2, 0
    ret
