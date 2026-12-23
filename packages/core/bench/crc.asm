; The CRC-32 of 32768 made-up bytes, 8 times over: shifts, tests and XOR.
bits 16
org 0x7C00
        mov     ax, 0x2000
        mov     ds, ax
        mov     eax, 1
        xor     di, di
fill:   imul    eax, eax, 1103515245
        add     eax, 12345
        mov     ebx, eax
        shr     ebx, 16
        mov     [di], bl
        inc     di
        jns     fill
        mov     bp, 8
        mov     eax, 0xFFFFFFFF
pass:   xor     si, si
byte1:  xor     al, [si]
        mov     cx, 8
bit1:   shr     eax, 1
        jnc     zero
        xor     eax, 0xEDB88320
zero:   dec     cx
        jnz     bit1
        inc     si
        jns     byte1
        dec     bp
        jnz     pass
        not     eax
        hlt
