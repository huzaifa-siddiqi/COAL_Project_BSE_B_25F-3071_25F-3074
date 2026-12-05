; Module 11 - ENEMIES

; kind, action, x, y, direction, fractional x, timer, fall speed
%macro ACTOR 3
    db %1, WALKING
    dw %2, 144, %3, 0, 0, 0
%endmacro

originalActors:
    ACTOR GOOMBA, 168, -1
    ACTOR KOOPA,  352,  1
    ACTOR GOOMBA, 400, -1
    ACTOR GOOMBA, 464, -1
    ACTOR KOOPA,  688,  1
    ACTOR GOOMBA, 752, -1
    times RECORD_SIZE * 2 db 0       ; two mushroom slots

ACTOR_COUNT equ ($ - originalActors) / RECORD_SIZE
actors times ACTOR_COUNT * RECORD_SIZE db 0
actorsEnd:

; moveActor(record): move one enemy or mushroom; fall one pixel
; at a time so a fast actor cannot pass through the ground.
moveActor:
    push bp
    mov bp, sp
    pusha
    mov si, [bp+4]
    mov ax, [si+POS_X]
    sub ax, [camera]
    cmp byte [si+KIND], MUSHROOM
    jne .leftLimit
    cmp ax, -16
    jle near .remove
.leftLimit:
    cmp ax, -32
    jl near .remove
    cmp ax, SCREEN_W+16
    jg near .done
    cmp byte [si+ACTION], FLAT
    jne near .active
    dec word [si+WAIT_TIME]
    jz near .remove
    jmp .done
.active:
    cmp word [si+WAIT_TIME], 0
    je near .speed
    dec word [si+WAIT_TIME]
.speed:
    cmp byte [si+ACTION], SHELL
    je near .fall
    mov ax, 0080h
    cmp byte [si+KIND], GOOMBA
    je near .speedReady
    mov ax, 00C0h
    cmp byte [si+KIND], KOOPA
    je near .shellSpeed
    mov ax, 0100h
.shellSpeed:
    cmp byte [si+ACTION], SLIDING
    jne near .speedReady
    mov ax, 0300h
.speedReady:
    add ax, [si+FRACTION]
    mov [si+FRACTION], al
    xor cx, cx
    mov cl, ah
    test cx, cx
    jz near .fall
.step:
    mov dx, [si+POS_X]
    add dx, [si+DIRECTION]
    cmp dx, 0
    jl near .turn
    cmp dx, WORLD_W-16
    jg near .turn
    mov di, dx
    cmp word [si+DIRECTION], 0
    jl near .wallProbe
    add di, 15
.wallProbe:
    mov bx, [si+POS_Y]
    add bx, 15
    SOLID_AT di, bx
    test ax, ax
    jnz near .turn
    cmp byte [si+KIND], KOOPA
    jne near .move
    cmp byte [si+ACTION], WALKING
    jne near .move
    inc bx
    SOLID_AT di, bx
    test ax, ax
    jz near .turn
.move:
    mov [si+POS_X], dx
    dec cx
    jnz near .step
    jmp .fall
.turn:
    neg word [si+DIRECTION]
.fall:
    mov cx, [si+FALL_SPEED]
    cmp cx, 6
    jae near .falling
    inc cx
.falling:
    mov [si+FALL_SPEED], cx
.drop:
    mov bx, [si+POS_Y]
    add bx, 16
    mov dx, [si+POS_X]
    add dx, 2
    SOLID_AT dx, bx
    test ax, ax
    jnz near .land
    add dx, 11
    SOLID_AT dx, bx
    test ax, ax
    jnz near .land
    inc word [si+POS_Y]
    dec cx
    jnz near .drop
    cmp word [si+POS_Y], 192
    jl near .done
.remove:
    mov byte [si+KIND], 0
    jmp .done
.land:
    mov word [si+FALL_SPEED], 0
.done:
    popa
    pop bp
    ret 2

; actorPairs: compare each pair once. Walking enemies turn away;
; sliding shells remove other enemies and award 500 points.
actorPairs:
    pusha
    mov si, actors
.outer:
    cmp si, actorsEnd
    jae near .done
    mov di, si
.inner:
    add di, RECORD_SIZE
    cmp di, actorsEnd
    jae near .next
    cmp byte [si+KIND], 0
    je near .next
    cmp byte [di+KIND], 0
    je near .inner
    cmp byte [si+KIND], MUSHROOM
    je near .next
    cmp byte [di+KIND], MUSHROOM
    je near .inner
    cmp byte [si+ACTION], FLAT
    je near .next
    cmp byte [di+ACTION], FLAT
    je near .inner
    mov ax, [si+POS_X]
    sub ax, [camera]
    cmp ax, SCREEN_W+16
    jg near .next

    push word 16
    push word 16
    push word [di+POS_Y]
    push word [di+POS_X]
    push word 16
    push word 16
    push word [si+POS_Y]
    push word [si+POS_X]
    call overlap
    test ax, ax
    jz near .inner
    cmp byte [si+ACTION], SLIDING
    jne near .otherShell
    mov byte [di+KIND], 0
    POINTS 500
    jmp .inner
.otherShell:
    cmp byte [di+ACTION], SLIDING
    jne near .turn
    mov byte [si+KIND], 0
    POINTS 500
    jmp .next
.turn:
    mov ax, -1
    mov bx, [si+POS_X]
    cmp bx, [di+POS_X]
    jle near .away
    neg ax
.away:
    mov [si+DIRECTION], ax
    neg ax
    mov [di+DIRECTION], ax
    jmp .inner
.next:
    add si, RECORD_SIZE
    jmp .outer
.done:
    popa
    ret

; heroContact(record): resolve mushroom, kick, stomp or damage.
heroContact:
    push bp
    mov bp, sp
    pusha
    mov si, [bp+4]
    cmp byte [si+ACTION], FLAT
    je near .done
    cmp byte [si+KIND], 0
    je near .done
    call heroHeight
    mov dx, [feetY]
    sub dx, ax
    mov bx, [heroX]
    add bx, 2
    push word 16
    push word 16
    push word [si+POS_Y]
    push word [si+POS_X]
    push ax
    push word 12
    push dx
    push bx
    call overlap
    test ax, ax
    jz near .done

    cmp byte [si+KIND], MUSHROOM
    jne near .enemy
    mov byte [si+KIND], 0
    mov word [hp], 2
    POINTS 1000
    jmp .done
.enemy:
    cmp byte [si+ACTION], SHELL
    jne near .stompTest
    mov byte [si+ACTION], SLIDING
    mov word [si+WAIT_TIME], 8
    mov ax, 1
    mov dx, [heroX]
    cmp dx, [si+POS_X]
    jle near .kick
    neg ax
.kick:
    mov [si+DIRECTION], ax
    POINTS 400
    jmp .done
.stompTest:
    cmp word [si+WAIT_TIME], 0
    jne near .done
    cmp word [speedY], 0
    jle near .damage
    mov ax, [si+POS_Y]
    add ax, 8
    cmp [oldFeet], ax
    jg near .damage

    ; Mario landed on the upper half of the enemy.
    mov ax, [si+POS_Y]
    mov [feetY], ax
    mov byte [yFraction], 0
    mov word [grounded], 0
    mov word [speedY], -0400h
    cmp byte [keys+SPACE_KEY], 0
    je near .chain
    mov word [speedY], -0700h
.chain:
    mov bx, [chain]
    cmp bx, 10
    jae near .chainLife
    inc word [chain]
    shl bx, 1
    push word [chainPoints+bx]
    call addScore
    jmp .changeEnemy
.chainLife:
    call extraLife
.changeEnemy:
    cmp byte [si+KIND], GOOMBA
    jne near .stopShell
    mov byte [si+ACTION], FLAT
    mov word [si+WAIT_TIME], 18
    jmp .done
.stopShell:
    mov byte [si+ACTION], SHELL
    mov word [si+FRACTION], 0
    jmp .done
.damage:
    cmp word [immune], 0
    jne near .done
    cmp word [hp], 2
    jne near .die
    mov word [hp], 1
    mov word [immune], 37
    jmp .done
.die:
    call startDeath
.done:
    popa
    pop bp
    ret 2
