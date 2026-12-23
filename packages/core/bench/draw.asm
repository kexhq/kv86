; Fills 24 overlapping boxes, pixel by pixel through the latches, and adds up
; what the first plane then holds. Starts in the 16-colour 640x480 mode.
bits 16
org 0x7C00
        cld
        mov     ax, 0xA000
        mov     es, ax
        mov     dx, 0x3CE
        mov     ax, 0x0F01              ; enable set/reset on all planes
        out     dx, ax
        mov     bp, 24
box:    mov     ax, bp                  ; the colour
        and     al, 15
        mov     ah, al
        mov     al, 0
        mov     dx, 0x3CE
        out     dx, ax
        mov     al, 8                   ; from here on, the bit mask
        out     dx, al
        inc     dx
        mov     bx, bp                  ; top: 16 lines for every box
        shl     bx, 4
        mov     si, 60                  ; 60 lines
line:   mov     cx, bp                  ; left: 20 pixels for every box
        imul    cx, cx, 20
        mov     word [0x7000], 100      ; 100 pixels
pixel:  imul    di, bx, 80
        mov     ax, cx
        shr     ax, 3
        add     di, ax
        push    cx
        and     cl, 7
        mov     al, 0x80
        shr     al, cl
        pop     cx
        out     dx, al
        xchg    [es:di], al
        inc     cx
        dec     word [0x7000]
        jnz     pixel
        inc     bx
        dec     si
        jnz     line
        dec     bp
        jnz     box
        xor     ebx, ebx
        xor     si, si
        mov     dx, 38400
sum:    movzx   eax, byte [es:si]
        add     ebx, eax
        inc     si
        dec     dx
        jnz     sum
        mov     eax, ebx
        hlt
