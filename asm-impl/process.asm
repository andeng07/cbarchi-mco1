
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
    push r9

    cmp edx, 0
    je end

    sub rsp, 80

    mov r12, rcx ; receipts[]
    mov r13, r8 ; dailyRevenue[]
    mov r14, [rsp + 192] ; weeklyRevenue[]
    mov r15, [rsp + 208] ; monthlyRevenue[] 
    mov rsi, [rsp + 224] ; quarterlyRevenue[]
    mov rdi, [rsp + 240] ; yearlyRevenue[]

    mov qword [rsp + 0], 0 ; dayIndex = 0
    mov qword [rsp + 8], 0 ; weekIndex= 0
    mov qword [rsp + 16], 0 ; monthIndex = 0
    mov qword [rsp + 24], 0 ; quarterIndex = 0
    mov qword [rsp + 32], 0 ; yearIndex = 0

    mov eax, [r12 + 4]
    mov [rsp + 40], eax

    movzx eax, word [r12 + 4]
    mov [rsp + 44], eax

    movzx eax, byte [r12 + 6]
    mov [rsp + 48], eax

    movzx eax, byte [r12 + 7]
    sub eax, 1
    mov edx, 0
    mov ecx, 7
    div ecx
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
    jge print_all

    mov r10, rbx
    imul r10, 8

    mov eax, [r12 + r10]
    mov r11, rax

    mov eax, [r12 + r10 + 4]
    cmp eax, [rsp + 40]
    je add_daily
    inc qword [rsp]
    mov [rsp + 40], eax 

add_daily:
    mov rax, [rsp]
    cmp eax, [rsp + 80]
    jge weekly
    add [r13 + rax*8], r11

;TOTAL WEEKLY GROSS SALES
weekly: 
    movzx eax, byte [r12 + r10 + 7]
    sub eax, 1
    mov edx, 0
    mov ecx, 7
    div ecx
    mov ecx, eax

    movzx eax, word [r12 + r10 + 4]
    cmp eax, [rsp + 44]
    jne new_week

    movzx eax, byte [r12 + r10 + 6]
    cmp eax, [rsp + 48]
    jne new_week

    cmp ecx, [rsp + 52]
    je add_weekly

new_week:
    inc qword [rsp + 8]
    mov [rsp + 52], ecx             

add_weekly:
    mov rax, [rsp + 8]
    cmp eax, [rsp + 200]
    jge monthly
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
    cmp eax, [rsp + 216]
    jge quarterly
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
    cmp eax, [rsp + 232]
    jge yearly
    add [rsi + rax*8], r11

;TOTAL YEARLY GROSS SALES
yearly:
    movzx eax, word [r12 + r10 + 4]
    cmp eax, [rsp + 44]
    je add_yearly
    inc qword [rsp + 32]
add_yearly:
    mov rax, [rsp + 32]
    cmp eax, [rsp + 248]
    jge update_prev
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
    mov r9d, [rsp + 80]
    call print_array

    lea rcx, [weeklyHeading]
    lea rdx, [weeklyPrint]
    mov r8, r14
    mov r9d, [rsp + 200]
    call print_array

    lea rcx, [monthlyHeading]
    lea rdx, [monthlyPrint]
    mov r8, r15
    mov r9d, [rsp + 216]
    call print_array

    lea rcx, [quarterlyHeading]
    lea rdx, [quarterlyPrint]
    mov r8, rsi
    mov r9d, [rsp + 232]
    call print_array

    lea rcx, [yearlyHeading]
    lea rdx, [yearlyPrint]
    mov r8, rdi
    mov r9d, [rsp + 248]
    call print_array

    add rsp, 80

end:
    pop r9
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
    cmp r8, 0
    je skip

    mov rcx, r12
    mov edx, ebx
    call printf

skip:
    inc ebx
    jmp loop

done:
    add rsp, 40
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
