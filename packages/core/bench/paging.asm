; In 32-bit protected mode with paging on, writes and adds up 512 KB whose
; pages lie shuffled in memory, along the pages and across them.
bits 16
org 0x7C00
        cli
        lgdt    [gdtr]
        mov     eax, cr0
        or      al, 1
        mov     cr0, eax
        jmp     dword 8:flat
gdtr:   dw      23
        dd      gdt
gdt:    dq      0
        dq      0x00CF9A000000FFFF
        dq      0x00CF92000000FFFF
bits 32
flat:   mov     ax, 16
        mov     ds, ax
        mov     es, ax
        mov     ss, ax
        mov     esp, 0x7000
        ; The first 2 MB where they are, then 128 pages at 4 MB, shuffled.
        mov     dword [0x10000], 0x11003
        mov     dword [0x10004], 0x12003
        xor     ecx, ecx
same:   mov     eax, ecx
        shl     eax, 12
        or      eax, 3
        mov     [0x11000+ecx*4], eax
        inc     ecx
        cmp     ecx, 512
        jb      same
        xor     ecx, ecx
mix:    imul    eax, ecx, 37
        and     eax, 127
        shl     eax, 12
        add     eax, 0x100003
        mov     [0x12000+ecx*4], eax
        inc     ecx
        cmp     ecx, 128
        jb      mix
        mov     eax, 0x10000
        mov     cr3, eax
        mov     eax, cr0
        or      eax, 0x80000000
        mov     cr0, eax
        jmp     paged
paged:  xor     ebx, ebx
        mov     ebp, 3
pass:   mov     edi, 0x400000
write:  lea     eax, [edi+ebp]
        mov     [edi], eax
        add     edi, 4
        cmp     edi, 0x480000
        jb      write
        xor     esi, esi
across: lea     edi, [0x400000+esi]
page:   add     ebx, [edi]
        add     edi, 4096
        cmp     edi, 0x480000
        jb      page
        rol     ebx, 1
        add     esi, 4
        cmp     esi, 4096
        jb      across
        dec     ebp
        jnz     pass
        mov     eax, ebx
        hlt
