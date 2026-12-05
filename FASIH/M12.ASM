; Module 12 - ITEMS

; takeCoin: award one coin and its points.
takeCoin:
    POINTS 200
    inc word [coins]
    cmp word [coins], 100
    jb near .done
    mov word [coins], 0
    call extraLife
.done:
    ret

; headHit(x,y): act on the solid tile that blocked the head.
headHit:
    push bp
    mov bp, sp
    pusha
    mov cx, [bp+4]
    mov dx, [bp+6]
    TILE_AT cx, dx
    cmp al, 'B'
    jne near .coin
    cmp word [hp], 2
    jne near .done
    mov byte [bx], '.'
    POINTS 50
    jmp .done
.coin:
    cmp al, '?'
    jne near .mush
    mov byte [bx], 'E'
    call takeCoin
    jmp .done
.mush:
    cmp al, 'M'
    jne near .done
    mov byte [bx], 'E'
    mov si, actors + 6*RECORD_SIZE
    cmp byte [si+KIND], 0
    je near .spawn
    add si, RECORD_SIZE
.spawn:
    and cx, 0FFF0h
    and dx, 0FFF0h
    sub dx, 16
    mov byte [si+KIND], MUSHROOM
    mov byte [si+ACTION], WALKING
    mov [si+POS_X], cx
    mov [si+POS_Y], dx
    mov word [si+DIRECTION], 1
    mov word [si+FRACTION], 0
    mov word [si+FALL_SPEED], 0
    mov word [si+WAIT_TIME], 0
.done:
    popa
    pop bp
    ret 4

; checkMapObjects: walk across the tiles touched by Mario's hitbox.
; Coin tiles are cleared immediately. Flag contact starts the win.
checkMapObjects:
    pusha
    call heroHeight
    mov si, [feetY]
    sub si, ax
    and si, 0FFF0h
.row:
    cmp si, [feetY]
    jge near .done
    mov dx, [heroX]
    add dx, 2
    mov di, [heroX]
    add di, 13
    and dx, 0FFF0h
.col:
    TILE_AT dx, si
    cmp al, 'o'
    jne near .flag
    mov byte [bx], '.'
    call takeCoin
    jmp .next
.flag:
    cmp al, 'F'
    jne near .next
    mov [flagX], dx
    mov [heroX], dx
    mov word [state], WINNING
    mov word [stateTicks], 0
    mov ax, [feetY]
    shr ax, 4
    mov cx, 5000
    cmp ax, 3
    jbe near .award
    mov cx, 2000
    cmp ax, 4
    je near .award
    mov cx, 800
    cmp ax, 5
    je near .award
    mov cx, 400
    cmp ax, 7
    jbe near .award
    mov cx, 100
.award:
    push cx
    call addScore
    jmp .done
.next:
    add dx, 16
    cmp dx, di
    jle near .col
    add si, 16
    jmp .row
.done:
    popa
    ret
