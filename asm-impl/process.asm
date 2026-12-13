
; parameters passed in RCX (receipts), RDX (totalsize), R8(dailyrevenue), R9(dailysize), stack respectively
; first 8 bytes are reserved for the return address, 32 bytes for shadow space (rcx, rdx, r8, r9)
; each stack slot are 8 bytes

default rel

section .data
    dailyHeading db 10, "Daily Gross Sales", 10, 0
    dailyPrint db "Day %u: %llu", 10, 0

    weeklyHeading db 10, "Weekly Gross Sales", 10, 0
    weeklyPrint db "Week %u: %llu", 10, 0

    monthlyHeading db 10, "Monthly Gross Sales", 10, 0
    monthlyPrint db "Month %u: %llu", 10, 0

    quarterlyHeading db 10, "Quarterly Gross Sales", 10, 0
    quarterlyPrint db "Quarter %u: %llu", 10, 0

    yearlyHeading db 10, "Yearly Gross Sales", 10, 0
    yearlyPrint db "Year %u: %llu", 10, 0

    tdow dd 0,3,2,5,0,3,5,1,4,6,2,4
    tcum dd 0,31,59,90,120,151,181,212,243,273,304,334

section .text
    global process
    extern printf

process:
    ;save the nonvolatile registers
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    push r14
    push r15
    push rdx

    cmp edx, 0
    je end

    sub rsp, 88

    mov r12, rcx ; receipts[]
    mov r13, r8 ; dailyRevenue[]
    mov r14, r9 ; weeklyRevenue[]
    mov r15, [rsp + 192] ; monthlyRevenue[] 
    mov rsi, [rsp + 200] ; quarterlyRevenue[]
    mov rdi, [rsp + 208] ; yearlyRevenue[]

    mov qword [rsp + 0], 0 ; dayIndex = 0
    mov qword [rsp + 8], 0 ; weekIndex = 0
    mov qword [rsp + 16], 0 ; monthIndex = 0
    mov qword [rsp + 24], 0 ; quarterIndex = 0
    mov qword [rsp + 32], 0 ; yearIndex = 0

    mov eax, [r12 + 4]
    mov [rsp + 40], eax

    movzx eax, word [r12 + 4]
    mov [rsp + 44], eax

    movzx eax, byte [r12 + 6]
    mov [rsp + 48], eax

    movzx ecx, word [r12 + 4]
    movzx edx, byte [r12 + 6]
    movzx r8d, byte [r12 + 7]
    call iso_week
    mov [rsp + 52], eax

    movzx eax, byte [r12 + 6]
    sub eax, 1
    mov edx, 0
    mov ecx, 3
    div ecx
    mov [rsp + 56], eax

    mov ebx, 0

;TOTAL DAILY GROSS SALES
daily: 
    cmp ebx, [rsp+88]
    jge finish

    xor r9d, r9d

    mov r10, rbx
    imul r10, 8

    mov eax, [r12 + r10]
    mov r11, rax

    mov eax, [r12 + r10 + 4]
    cmp eax, [rsp + 40]
    je add_daily
    inc qword [rsp]
    mov [rsp + 40], eax
    mov r9d, 1

add_daily:
    mov rax, [rsp]
    add [r13 + rax*8], r11

;TOTAL WEEKLY GROSS SALES
weekly:
    test r9d, r9d
    jz add_weekly

    movzx ecx, word [r12 + r10 + 4]
    movzx edx, byte [r12 + r10 + 6]
    movzx r8d, byte [r12 + r10 + 7]
    call iso_week
    mov ecx, eax

    movzx eax, word [r12 + r10 + 4]
    cmp eax, [rsp + 44]
    jne new_week

    cmp ecx, [rsp + 52]
    je add_weekly

new_week:
    inc qword [rsp + 8]
    mov [rsp + 52], ecx

add_weekly:
    mov rax, [rsp + 8]
    add [r14 + rax*8], r11

;TOTAL MONTHLY GROSS SALES
monthly:
    movzx eax, word [r12 + r10 + 4]
    cmp eax, [rsp + 44]
    jne new_month

    movzx eax, byte [r12 + r10 + 6]
    cmp eax, [rsp + 48]
    je add_monthly

new_month:
    inc qword [rsp + 16]

add_monthly:
    mov rax, [rsp + 16]
    add [r15 + rax*8], r11

;TOTAL QUARTERLY GROSS SALES
quarterly:
    movzx eax, byte [r12 + r10 + 6]
    sub eax, 1
    mov edx, 0
    mov ecx, 3
    div ecx
    mov ecx, eax

    movzx eax, word [r12 + r10 + 4]
    cmp eax, [rsp + 44]
    jne new_quarter

    cmp ecx, [rsp + 56]
    je add_quarterly

new_quarter:
    inc qword [rsp + 24]
    mov [rsp + 56], ecx

add_quarterly:
    mov rax, [rsp + 24]
    add [rsi + rax*8], r11

;TOTAL YEARLY GROSS SALES
yearly:
    movzx eax, word [r12 + r10 + 4]
    cmp eax, [rsp + 44]
    je add_yearly
    inc qword [rsp + 32]

add_yearly:
    mov rax, [rsp + 32]
    add [rdi + rax*8], r11

update_prev:
    movzx eax, word [r12 + r10 + 4]
    mov [rsp + 44], eax
    movzx eax, byte [r12 + r10 + 6]
    mov [rsp + 48], eax

    add ebx, 1
    jmp daily

print_all:
    lea rcx, [dailyHeading]
    lea rdx, [dailyPrint]
    mov r8, r13
    mov r9d, [rsp + 0]
    inc r9d
    call print_array

    lea rcx, [weeklyHeading]
    lea rdx, [weeklyPrint]
    mov r8, r14
    mov r9d, [rsp + 8]
    inc r9d
    call print_array

    lea rcx, [monthlyHeading]
    lea rdx, [monthlyPrint]
    mov r8, r15
    mov r9d, [rsp + 16]
    inc r9d
    call print_array

    lea rcx, [quarterlyHeading]
    lea rdx, [quarterlyPrint]
    mov r8, rsi
    mov r9d, [rsp + 24]
    inc r9d
    call print_array

    lea rcx, [yearlyHeading]
    lea rdx, [yearlyPrint]
    mov r8, rdi
    mov r9d, [rsp + 32]
    inc r9d
    call print_array

finish:
    add rsp, 88

end:
    pop rdx
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
 
print_array:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 40

    mov r12, rdx
    mov r13, r8
    mov r14d, r9d

    call printf
    mov ebx, 0
    
loop:
    cmp ebx, r14d
    jge done

    mov r8, [r13 + rbx*8]
    mov rcx, r12
    mov edx, ebx
    call printf

    inc ebx
    jmp loop

done:
    add rsp, 40
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

iso_week:
    push rbx
    push rsi
    push rdi
    mov esi, ecx
    mov ebx, edx
    mov edi, r8d

    mov eax, esi
    cmp ebx, 3
    jae .a
    dec eax
.a:
    call yearsum
    lea rcx, [tdow]
    add eax, [rcx + rbx*4 - 4]
    add eax, edi
    xor edx, edx
    mov ecx, 7
    div ecx
    mov r8d, edx
    test r8d, r8d
    jnz .b
    mov r8d, 7
.b:
    lea rcx, [tcum]
    mov r9d, [rcx + rbx*4 - 4]
    add r9d, edi
    cmp ebx, 2
    jbe .c
    mov eax, esi
    call isleap
    add r9d, eax
.c:
    mov eax, r9d
    sub eax, r8d
    add eax, 10
    xor edx, edx
    mov ecx, 7
    div ecx
    mov edi, eax

    mov eax, esi
    call weeksinyear
    cmp edi, eax
    jbe .d
    mov edi, 1
.d:
    test edi, edi
    jnz .e
    mov eax, esi
    dec eax
    call weeksinyear
    mov edi, eax
.e:
    mov eax, edi
    pop rdi
    pop rsi
    pop rbx
    ret

yearsum:
    push rbx
    push rdi
    mov ebx, eax
    mov edi, eax
    mov eax, ebx
    shr eax, 2
    add edi, eax
    mov eax, ebx
    xor edx, edx
    mov ecx, 100
    div ecx
    sub edi, eax
    mov eax, ebx
    xor edx, edx
    mov ecx, 400
    div ecx
    add edi, eax
    mov eax, edi
    pop rdi
    pop rbx
    ret

weeksinyear:
    push rbx
    mov ebx, eax
    call yearsum
    xor edx, edx
    mov ecx, 7
    div ecx
    cmp edx, 4
    je .w53
    lea eax, [rbx - 1]
    call yearsum
    xor edx, edx
    mov ecx, 7
    div ecx
    cmp edx, 3
    je .w53
    mov eax, 52
    pop rbx
    ret
.w53:
    mov eax, 53
    pop rbx
    ret

isleap:
    push rbx
    mov ebx, eax
    xor edx, edx
    mov ecx, 400
    div ecx
    test edx, edx
    jz .yes
    mov eax, ebx
    xor edx, edx
    mov ecx, 100
    div ecx
    test edx, edx
    jz .no
    mov eax, ebx
    xor edx, edx
    mov ecx, 4
    div ecx
    test edx, edx
    jz .yes
.no:
    xor eax, eax
    pop rbx
    ret
.yes:
    mov eax, 1
    pop rbx
    ret
