; Module 6 - CAMERA

; updateCamera: follow Mario after screen x = 160; scroll only right.
updateCamera:
    push ax
    mov ax, [heroX]
    sub ax, 160
    cmp ax, [camera]
    jle near .done
    cmp ax, CAMERA_MAX
    jle near .store
    mov ax, CAMERA_MAX
.store:
    mov [camera], ax
.done:
    pop ax
    ret
