; Module 10 - COLLIDE

; solidAt(x,y): AX = 1 for a wall or floor, otherwise 0.
solidAt:
    push bp
    mov bp, sp
    push bx
    TILE_AT word [bp+4], word [bp+6]
    cmp al, '.'
    je near .air
    cmp al, 'o'
    je near .air
    cmp al, 'F'
    je near .air
    mov ax, 1
    jmp .done
.air:
    xor ax, ax
.done:
    pop bx
    pop bp
    ret 4

; ---------------------- Enemies and power-ups ----------------------

; overlap(x1,y1,w1,h1,x2,y2,w2,h2): AX = 1 for overlapping boxes.
overlap:
    push bp
    mov bp, sp
    mov ax, [bp+4]
    add ax, [bp+8]
    cmp ax, [bp+12]
    jle near .no
    mov ax, [bp+12]
    add ax, [bp+16]
    cmp ax, [bp+4]
    jle near .no
    mov ax, [bp+6]
    add ax, [bp+10]
    cmp ax, [bp+14]
    jle near .no
    mov ax, [bp+14]
    add ax, [bp+18]
    cmp ax, [bp+6]
    jle near .no
    mov ax, 1
    jmp .done
.no:
    xor ax, ax
.done:
    pop bp
    ret 16
