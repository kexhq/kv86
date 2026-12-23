; Adds up 100000 greatest common divisors: 32-bit MUL and DIV.
bits 16
org 0x7C00
        xor     ebp, ebp
        mov     ecx, 100000
next:   mov     eax, ecx
        imul    eax, eax, 1103515245
        add     eax, 12345
        mov     ebx, 1396755360
gcd:    xor     edx, edx
        div     ebx
        mov     eax, ebx
        mov     ebx, edx
        test    ebx, ebx
        jnz     gcd
        add     ebp, eax
        dec     ecx
        jnz     next
        mov     eax, ebp
        hlt
