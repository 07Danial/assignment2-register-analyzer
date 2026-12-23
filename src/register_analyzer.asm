section .data
    value_a   dq 100
    value_b   dq 250
    value_c   dq 500
    byte_data db 0x3A
    word_data dw 0x1234

section .text
global main

main:
    mov rbp, rsp; for correct debugging
    push rbx

    ; Load values into registers
    mov rax, [rel value_a]
    mov rbx, [rel value_b]
    mov rcx, [rel value_c]
    mov al, [rel byte_data]
    mov dx, [rel word_data]
    nop

    ; Demonstrate register relationships
    mov rax, 0x123456789ABCDEF0
    nop

    mov al, 0x55
    nop

    mov ax, 0x1122
    nop

    mov eax, 0xAABBCCDD
    nop

    pop rbx
    xor eax, eax
    ret