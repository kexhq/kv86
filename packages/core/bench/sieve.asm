; Counts the primes below 32768, 40 times over: loads, stores and branches.
bits 16
org 0x7C00
        mov     ax, 0x2000
        mov     es, ax
        cld
        mov     dx, 40
pass:   xor     di, di
        xor     ax, ax
        mov     cx, 16384
        rep     stosw
        xor     bx, bx
        mov     si, 2
next:   cmp     byte [es:si], 0
        jne     skip
        inc     bx
        mov     di, si
        add     di, si
        js      skip
mark:   mov     byte [es:di], 1
        add     di, si
        jns     mark
skip:   inc     si
        jns     next
        dec     dx
        jnz     pass
        movzx   eax, bx
        hlt
