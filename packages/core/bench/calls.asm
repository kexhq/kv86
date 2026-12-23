; The 25th Fibonacci number, the slow way: calls, returns and the stack.
bits 16
org 0x7C00
        push    word 25
        call    fib
        hlt
fib:    push    bp
        mov     bp, sp
        movzx   eax, word [bp+4]
        cmp     ax, 2
        jb      done
        dec     ax
        push    ax
        call    fib
        add     sp, 2
        push    eax
        mov     ax, [bp+4]
        sub     ax, 2
        push    ax
        call    fib
        add     sp, 2
        pop     edx
        add     eax, edx
done:   pop     bp
        ret
