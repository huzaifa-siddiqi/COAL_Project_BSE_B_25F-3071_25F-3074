; Module 4 - SPRITES

; Each row has 16 ASCII digits. Zero means transparent.
spriteColours db 0,0,15,6,1,43,14
standArt:
    times 2 db '0000111111000000'
    times 2 db '0011111111111100'
    times 2 db '0000335555220000'
    times 2 db '0000335555555500'
    times 2 db '0000114411110000'
    times 2 db '0055114444115500'
    times 2 db '0000440000440000'
    times 2 db '0033330000333300'
runArt:
    times 2 db '0000111111000000'
    times 2 db '0011111111111100'
    times 2 db '0000335555220000'
    times 2 db '0000335555555500'
    times 2 db '0055114411110000'
    times 2 db '0000114444445500'
    times 2 db '0044440000440000'
    times 2 db '3333000000333300'
jumpArt:
    times 2 db '0000111111000055'
    times 2 db '0011111111111155'
    times 2 db '0000335555221100'
    times 2 db '0000335555551100'
    times 2 db '0055114444110000'
    times 2 db '0000114444440000'
    times 2 db '0044440000444400'
    times 2 db '3333000000003333'
goomArt:
    times 2 db '0000001111000000'
    times 2 db '0000111111110000'
    times 2 db '0011111111111100'
    times 2 db '0011111111111100'
    times 2 db '0011221111221100'
    times 2 db '0011111111111100'
    times 2 db '0000330000330000'
    times 2 db '0033330000333300'
flatArt:
    times 2 db '0000000000000000'
    times 2 db '0000000000000000'
    times 2 db '0000000000000000'
    times 2 db '0000000000000000'
    times 2 db '0000000000000000'
    times 2 db '0000111111110000'
    times 2 db '0011112222111100'
    times 2 db '0033331111333300'
koopaArt:
    times 2 db '0000000011110000'
    times 2 db '0000001155221100'
    times 2 db '0000001155551100'
    times 2 db '0000111111550000'
    times 2 db '0011116611110000'
    times 2 db '0011111166110000'
    times 2 db '0000550000550000'
    times 2 db '0033330000333300'
shellArt:
    times 2 db '0000000000000000'
    times 2 db '0000000000000000'
    times 2 db '0000111111110000'
    times 2 db '0011116666111100'
    times 2 db '0011661111661100'
    times 2 db '0011116666111100'
    times 2 db '0022222222222200'
    times 2 db '0000330000330000'
shroomArt:
    times 2 db '0000001111000000'
    times 2 db '0000112222110000'
    times 2 db '0011112222111100'
    times 2 db '0011221111112200'
    times 2 db '1111111111111111'
    times 2 db '0000555555550000'
    times 2 db '0000553333550000'
    times 2 db '0000005555000000'
coinArt:
    times 2 db '0000006666000000'
    times 2 db '0000661111660000'
    times 2 db '0066111166116600'
    times 2 db '0066111166116600'
    times 2 db '0066111166116600'
    times 2 db '0066111166116600'
    times 2 db '0000661111660000'
    times 2 db '0000006666000000'
heartArt:
    times 2 db '0000000000000000'
    times 2 db '0011110000111100'
    times 2 db '1111111111111111'
    times 2 db '1111111111111111'
    times 2 db '0011111111111100'
    times 2 db '0000111111110000'
    times 2 db '0000001111000000'
    times 2 db '0000000000000000'
emptyHeart:
    times 2 db '0000000000000000'
    times 2 db '0011110000111100'
    times 2 db '1100001111000011'
    times 2 db '1100000000000011'
    times 2 db '0011000000001100'
    times 2 db '0000110000110000'
    times 2 db '0000001111000000'
    times 2 db '0000000000000000'

; drawSprite(x,y,address,colour,scale,mirror): draw into ES.
; Parameters are stack words. No return value. Preserve all registers.
drawSprite:
    push bp
    mov bp, sp
    pusha
    mov dx, [bp+6]
    mov si, [bp+8]
    mov cx, 16
.row:
    push cx
    mov di, [bp+12]
    shr di, 1                   ; normal = 1 row, tall = 2
.scanline:
    push si
    cmp dx, SCREEN_H
    jae .endLine
    mov ax, dx
    shl ax, 8
    mov bx, dx
    shl bx, 6
    add ax, bx                  ; y * 320 as in FillRect
    push di
    mov di, ax
    mov bx, [bp+4]
    cmp word [bp+14], 0
    je .columns
    add si, 15
.columns:
    mov cx, 16
.pixel:
    mov al, [si]
    sub al, '0'
    jz .advance
    cmp bx, SCREEN_W
    jae .advance
    cmp al, 1
    jne .detail
    mov ax, [bp+10]
    jmp .paint
.detail:
    push bx
    xor ah, ah
    mov bx, ax
    mov al, [spriteColours+bx]
    pop bx
.paint:
    mov [es:bx+di], al
.advance:
    inc bx
    inc si
    cmp word [bp+14], 0
    je .next
    sub si, 2
.next:
    loop .pixel
    pop di
.endLine:
    pop si
    inc dx
    dec di
    jnz .scanline
    add si, 16
    pop cx
    dec cx
    jnz near .row
    popa
    pop bp
    ret 12
