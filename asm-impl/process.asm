default rel

; parameters passed in RCX (receipts), RDX (totalsize), R8(dailyrevenue), R9(dailysize), stack respectively
; first 8 bytes are reserved for the return address, 32 bytes for shadow space (rcx, rdx, r8, r9)
; each stack slot are 8 bytes

section .data
    print_daily_header db "Daily Gross Sales", 10, 0
    print_daily_gs db "Day %u: %llu", 10, 0
    print_yearly_header db "Yearly Gross Sales", 10, 0
    print_yearly_gs db "Year %u: %llu", 10, 0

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

    ;9*8 = 72

    ;PROCESS RECEIPTS

    mov r12, rcx ; receipts[]
    mov r13, r8 ; dailyRevenue[]
    mov r14, [rsp + 112] ; weeklyRevenue[] 72+40 = 112
    mov r15, [rsp + 128] ; monthlyRevenue[]
    mov rsi, [rsp + 144] ; quarterlyRevenue[]
    mov rdi, [rsp + 160] ; yearlyRevenue[]

    ;price 4bytes, year 2 bytes, month 1 byte , day 1 byte
    movzx r8d, word [r12 + 4] ; to store starting year from receipt
    movzx eax, byte [r12 + 6] ; starting month
    movzx ebx, byte [r12 + 7] ; starting day

    ;get starting date and convert to total number of days
    mov r9d, r8d
    imul r9d, 360 ; convert years into days
    sub eax, 1
    imul eax, 30 ;convert months into days
    add r9d, eax ;
    sub ebx, 1
    add r9d, ebx

    mov ebx, 0

fill_arrays:
    cmp ebx, [rsp+8]
    jge daily

    mov r10, rbx
    imul r10, 8

    mov eax, [r12 + r10]
    mov r11, rax

    movzx ecx, word [r12 + r10 + 4] ; year
    movzx eax, byte [r12 + r10 + 6] ; month
    movzx edx, byte [r12 + r10 + 7] ; day

    ;get current date and convert to total number of days
    imul ecx, 360
    sub eax, 1
    imul eax, 30
    add ecx, eax
    sub edx, 1
    add ecx, edx

    sub ecx, r9d ; subtract current date from start date to get day index
    cmp ecx, 0 ; if date is earlier than first receipt, go to next receipt
    jl yearly_index

    cmp ecx, [rsp] ; if daily index >= dailySize, skip
    jge yearly_index

    mov rax, rcx
    imul rax, 8
    add [r13 + rax], r11 ; add price to total daily revenue

yearly_index:
    movzx ecx, word [r12 + r10 + 4] ; this receipt's year
    sub ecx, r8d

    cmp ecx, [rsp + 168]
    jge next_receipt
    add [rdi + rcx * 8], r11

next_receipt:
    add ebx, 1
    jmp fill_arrays

;TOTAL DAILY GROSS SALES
daily:
    sub rsp, 32

    lea rcx, [print_daily_header]
    call printf

    mov ebx, 0

daily_gs:
    cmp ebx, [rsp + 32]
    jge daily_end

    mov r8, [r13 + rbx * 8]
    cmp r8, 0
    je skip_print_d
    lea rcx, [print_daily_gs]
    mov edx, ebx
    call printf

    add ebx, 1
    jmp daily_gs

skip_print_d:
    add ebx, 1
    jmp daily_gs

daily_end:
    add rsp, 32
;    jmp end

;TOTAL WEEKLY GROSS SALES

;TOTAL MONTHLY GROSS SALES

;TOTAL QUARTERLY GROSS SALES

;TOTAL YEARLY GROSS SALES
yearly:
    sub rsp, 32

    lea rcx, [print_yearly_header]
    call printf

    mov ebx, 0

yearly_gs:
    cmp ebx, [rsp + 200]
    jge yearly_end

    mov r8, [rdi + rbx * 8]
    cmp r8, 0
    je skip_print_y

    lea rcx, [print_yearly_gs]
    movzx edx, word [r12 + 4]
    add edx, ebx
    call printf

    add ebx, 1
    jmp yearly_gs

skip_print_y:
    add ebx, 1
    jmp yearly_gs

yearly_end:
    add rsp, 32
    jmp end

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
