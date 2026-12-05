; Module 2 - VIDEO

; fillRect(x,y,width,height,colour): clip the rectangle, then
; write one horizontal row at a time. All registers preserved.
fillRect:
    push bp
    mov bp, sp
    pusha
    mov bx, [bp+4]
    mov dx, [bp+6]
    mov si, [bp+8]
    mov di, [bp+10]

    test bx, bx
    jns near .leftOK
    add si, bx
    xor bx, bx
.leftOK:
    test dx, dx
    jns near .topOK
    add di, dx
    xor dx, dx
.topOK:
    mov ax, SCREEN_W
    sub ax, bx
    cmp si, ax
    jle near .rightOK
    mov si, ax
.rightOK:
    mov ax, SCREEN_H
    sub ax, dx
    cmp di, ax
    jle near .bottomOK
    mov di, ax
.bottomOK:
    test si, si
    jle near .done
    test di, di
    jle near .done
    push di                         ; row count
    mov di, dx
    shl di, 8
    shl dx, 6
    add di, dx
    add di, bx
    pop dx
    mov ax, [bp+12]
    cld
.row:
    mov cx, si
    rep stosb
    add di, SCREEN_W
    sub di, si
    dec dx
    jnz near .row
.done:
    popa
    pop bp
    ret 10

; putPixel(x,y,colour): write a clipped pixel through fillRect.
putPixel:
    push bp
    mov bp, sp
    BOX [bp+4], [bp+6], 1, 1, [bp+8]
    pop bp
    ret 6
