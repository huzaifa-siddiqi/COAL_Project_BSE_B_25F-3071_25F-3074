; Module 5 - BUFFER

; ---------------------- Drawing ----------------------

; clearBuffer: fill the entire off-screen buffer with sky blue.
clearBuffer:
    pusha
    cld
    xor di, di
    mov ax, 0909h
    mov cx, 32000
    rep stosw
    popa
    ret

; present: copy the completed frame to VGA in one block move.
present:
    pusha
    push ds
    push es
    mov ax, [bufferSeg]
    mov ds, ax
    mov ax, 0A000h
    mov es, ax
    xor si, si
    xor di, di
    mov cx, 32000
    cld
    rep movsw
    pop es
    pop ds
    popa
    ret
