; Module 7 - KEYS

; keyboardISR: update held keys and remember new presses.
; Hardware input is port 60h. All interrupted registers preserved.
keyboardISR:
    push ax
    push bx
    in al, 60h
    cmp al, 0E0h
    je near .ack
    mov bl, al
    and bx, 007Fh
    test al, 80h
    jnz near .released
    cmp byte [cs:keys+bx], 0
    jne near .ack
    mov byte [cs:keys+bx], 1
    mov byte [cs:pressed+bx], 1
    jmp .ack
.released:
    mov byte [cs:keys+bx], 0
.ack:
    in al, 61h
    mov ah, al
    or al, 80h
    out 61h, al
    mov al, ah
    out 61h, al
    mov al, 20h
    out 20h, al
    pop bx
    pop ax
    iret
