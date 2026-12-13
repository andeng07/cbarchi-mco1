section .text
    global process

process:
    mov rax, 0 
    cmp edx, 0 
    je end 

loop:
    mov r9d, dword [rcx] 
    add rax, r9
    add rcx, 8 
    dec edx 
    cmp edx, 0 
    jne loop 
    jmp end

end:
    ret 
