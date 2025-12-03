; anuOS - 确保能运行的核心 (纯净版)
bits 32

; === 第1部分：Multiboot头 (必须在前8KB内) ===
section .multiboot
align 4
    dd 0x1BADB002      ; 魔数
    dd 0x00000003      ; 标志位
    dd -(0x1BADB002 + 0x00000003) ; 校验和

; === 第2部分：内核代码 ===
section .text
global _start
_start:
    ; 设置栈
    mov esp, stack_top
    
    ; 清屏 (黑色背景)
    mov edi, 0xB8000
    mov ecx, 80*25
    mov ax, 0x0F20     ; 白字黑底，空格
    rep stosw
    
    ; 重新定位到屏幕开始
    mov edi, 0xB8000
    
    ; 第1行：蓝色 Welcome
    mov esi, msg_welcome
    mov ah, 0x1F       ; 蓝底亮白字
    call print
    call delay
    
    ; 第2行：绿色 to
    mov edi, 0xB8000 + 160  ; 第二行
    mov esi, msg_to
    mov ah, 0x2F       ; 绿底亮白字
    call print
    call delay
    call delay         ; 更长延时
    
    ; 第3行：红色 anuOS!
    mov edi, 0xB8000 + 320  ; 第三行
    mov esi, msg_anuos
    mov ah, 0x4F       ; 红底亮白字
    call print
    
    ; 第4行：系统信息
    mov edi, 0xB8000 + 480  ; 第四行
    mov esi, msg_info
    mov ah, 0x0E       ; 黄字黑底
    call print
    
    ; 挂起系统
    cli
.hang:
    hlt
    jmp .hang

; === 第3部分：函数 ===
print:
    push eax
    push esi
    push edi
.print_loop:
    mov al, [esi]
    test al, al
    jz .done
    mov [edi], ax
    add edi, 2
    inc esi
    jmp .print_loop
.done:
    pop edi
    pop esi
    pop eax
    ret

delay:
    push ecx
    mov ecx, 0x3FFFF   ; 适中延时
.delay_loop:
    dec ecx
    jnz .delay_loop
    pop ecx
    ret

; === 第4部分：数据 ===
section .data
msg_welcome: db "Welcome", 0
msg_to:      db "to", 0
msg_anuos:   db "anuOS!", 0
msg_info:    db "VMware Ready!", 0

; === 第5部分：栈空间 ===
section .bss
stack_bottom:
    resb 2048          ; 2KB栈
stack_top:

; === 第6部分：文件大小控制 ===
; 确保总大小在4KB内（避免TIMES负数错误）
section .pad
file_size equ $ - $$
%if file_size < 4096
    times 4096 - file_size db 0
%else
    ; 如果超过，就填充到8KB
    times 8192 - file_size db 0
%endif