; Fills, copies, compares and searches 32 KB blocks, 60 times over: the
; repeated string instructions.
bits 16
org 0x7C00
        cld
        mov     ax, 0x2000
        mov     ds, ax
        mov     ax, 0x3000
        mov     es, ax
        xor     ebx, ebx
        mov     dx, 60
pass:   push    es
        push    ds
        pop     es
        xor     di, di
        mov     eax, 0x01010101
        mul     dl
        mov     ah, al
        mov     cx, 16384
        rep     stosw
        mov     byte [0x7FFF], 0xEE
        pop     es
        xor     si, si
        xor     di, di
        mov     cx, 8192
        rep     movsd
        mov     si, 1
        mov     di, 0x8002
        mov     cx, 0x7FF0
        rep     movsb
        xor     si, si
        xor     di, di
        mov     cx, 0x8000
        repe    cmpsb
        add     bx, di
        xor     di, di
        mov     al, 0xEE
        mov     cx, 0xFFFF
        repne   scasb
        add     ebx, edi
        add     ebx, [es:0xFFE0]        ; the end of the second copy
        dec     dx
        jnz     pass
        mov     eax, ebx
        hlt
