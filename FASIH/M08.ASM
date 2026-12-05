; Module 8 - TIMER

; timerISR: count BIOS ticks, then pass control to the old handler.
timerISR:
    pushf
    inc word [cs:ticks]
    popf
    jmp far [cs:oldTimer]
