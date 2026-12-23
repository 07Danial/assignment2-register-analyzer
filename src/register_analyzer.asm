section .data
    value_a   dq 100
    value_b   dq 250
    value_c   dq 500
    byte_data db 0x3A
    word_data dw 0x1234
    
    numbers         dq 10, 20, 30, 40, 50
    indirect_result dq 0
    second_result   dq 0
    third_result    dq 0
    fifth_result    dq 0
    
    bit_a      db 0x3C
    bit_b      db 0x0F

    and_result db 0
    or_result  db 0
    xor_result db 0
    not_result db 0
    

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

    ; Register and immediate addressing
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234
    nop

    ; Direct memory addressing
    mov rax, [rel numbers]
    nop

    ; Register indirect addressing
    lea rbx, [rel numbers]
    mov rax, [rbx]
    mov [rel indirect_result], rax
    nop

    ; Based-indexed addressing
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [rel third_result], rax
    nop

    ; Displacement addressing
    mov rax, [rbx + 8]
    mov [rel second_result], rax
    nop

    mov rcx, 3
    mov rax, [rbx + rcx*8 + 8]
    mov [rel fifth_result], rax
    nop

    
    ; Zero flag
    mov rax, 25
    sub rax, 25
    nop

    ; Carry and sign flags
    mov ax, 3
    sub ax, 5
    nop

    ; Overflow flag
    mov al, 127
    add al, 1
    nop
    
    ; AND
    mov al, [rel bit_a]
    and al, [rel bit_b]
    mov [rel and_result], al
    nop

    ; OR
    mov al, [rel bit_a]
    or al, [rel bit_b]
    mov [rel or_result], al
    nop

    ; XOR
    mov al, [rel bit_a]
    xor al, [rel bit_b]
    mov [rel xor_result], al
    nop

    ; NOT
    mov al, [rel bit_a]
    not al
    mov [rel not_result], al
    nop
    
    
    pop rbx
    xor eax, eax
    ret