; Module 9 - PLAYER

; heroHeight: AX = height in pixels. The feet stay fixed on growth.
heroHeight:
    mov ax, 16
    cmp word [hp], 2
    jne .done
    shl ax, 1
.done:
    ret

; ---------------------- Mario movement ----------------------

; updateHero: accelerate, brake, jump and move one axis at a time.
; A velocity of 0100h is one pixel per frame.
updateHero:
    pusha
    mov ax, [feetY]
    mov [oldFeet], ax
    mov ax, [speedX]
    mov cx, 0280h
    cmp byte [keys+SHIFT_KEY], 0
    je near .direction
    mov cx, 0480h
.direction:
    mov bl, [keys+RIGHT_KEY]
    sub bl, [keys+LEFT_KEY]
    jz near .friction
    js near .left
    mov word [faceLeft], 0
    mov dx, 0060h
    test ax, ax
    jns near .addRight
    mov dx, 00C0h
.addRight:
    add ax, dx
    cmp ax, cx
    jle near .saveX
    mov ax, cx
    jmp .saveX
.left:
    mov word [faceLeft], 1
    mov dx, 0060h
    test ax, ax
    jle near .addLeft
    mov dx, 00C0h
.addLeft:
    sub ax, dx
    neg cx
    cmp ax, cx
    jge near .saveX
    mov ax, cx
    jmp .saveX
.friction:
    test ax, ax
    jz near .saveX
    js near .slowLeft
    sub ax, 0040h
    jns near .saveX
    xor ax, ax
    jmp .saveX
.slowLeft:
    add ax, 0040h
    jle near .saveX
    xor ax, ax
.saveX:
    mov [speedX], ax

    ; Accumulate fractions, then move the remaining whole pixels.
    add [xFraction], al
    mov al, ah
    adc al, 0
    cbw
    mov cx, ax
    test cx, cx
    jz near .jump
    mov di, 1
    test cx, cx
    jns near .walkPixel
    neg cx
    neg di
.walkPixel:
    mov bx, [heroX]
    add bx, di
    cmp bx, [camera]
    jl near .wall
    cmp bx, WORLD_W-16
    jg near .wall
    mov dx, bx
    add dx, 2
    cmp di, 0
    jl near .edge
    add dx, 11
.edge:
    ; Sample bottom, middle and top, including the taller form.
    mov si, [feetY]
    dec si
    SOLID_AT dx, si
    test ax, ax
    jnz near .wall
    call heroHeight
    mov si, [feetY]
    sub si, ax
    SOLID_AT dx, si
    test ax, ax
    jnz near .wall
    add si, 15
    SOLID_AT dx, si
    test ax, ax
    jnz near .wall
    mov [heroX], bx
    dec cx
    jnz near .walkPixel
    jmp .jump
.wall:
    mov word [speedX], 0
    mov byte [xFraction], 0
.jump:
    cmp word [grounded], 0
    je near .release
    cmp byte [framePress+SPACE_KEY], 0
    je near .release
    mov word [speedY], -0900h
    mov word [grounded], 0
.release:
    cmp byte [keys+SPACE_KEY], 0
    jne near .gravity
    cmp word [speedY], -0380h
    jge near .gravity
    mov word [speedY], -0380h
.gravity:
    add word [speedY], 00A0h
    cmp word [speedY], 0800h
    jle near .vertical
    mov word [speedY], 0800h
.vertical:
    mov ax, [speedY]
    add [yFraction], al
    mov al, ah
    adc al, 0
    cbw
    mov cx, ax
    test cx, cx
    jz near .done
    mov word [grounded], 0
    mov di, 1
    test cx, cx
    jns near .verticalPixel
    neg cx
    neg di
.verticalPixel:
    ; Feet are exclusive. When falling, probe the current feet row.
    mov si, [feetY]
    cmp di, 0
    jg near .probe
    call heroHeight
    sub si, ax
    dec si
.probe:
    mov dx, [heroX]
    add dx, 2
    SOLID_AT dx, si
    test ax, ax
    jnz near .verticalHit
    add dx, 11
    SOLID_AT dx, si
    test ax, ax
    jnz near .verticalHit
    add [feetY], di
    dec cx
    jnz near .verticalPixel
    jmp .done
.verticalHit:
    mov word [speedY], 0
    mov byte [yFraction], 0
    cmp di, 0
    jl near .head
    mov word [grounded], 1
    mov word [chain], 0
    jmp .done
.head:
    push si
    push dx
    call headHit
.done:
    popa
    ret
