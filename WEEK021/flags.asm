;
; FILE: flags.asm
;
; DESCRIPTION:
; Shows four flags after additions of bytes.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PAIRS                         equ 5                             ; number of additions

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Pairs:
  db        1, 2                                                ; nothing special
  db        200, 100                                            ; too large without a sign
  db        100, 100                                            ; too large with a sign
  db        251, 5                                              ; the result is 0
  db        128, 128                                            ; everything at once
Text_Sum:
  db        "%3d + %3d = %3d", 0                                ; line for the numbers
Text_Flags:
  db        "   CF %d  ZF %d", 0                                ; line for two flags
Text_More:
  db        "  SF %d  OF %d", 10, 0                             ; line for two more

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Flags:
  resb      4                                                   ; one byte for each flag

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds pairs of bytes and shows the flags.
;
; @details The flags are stored right after the addition, because the next one changes them.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Pairs]                                        ; load address of the first pair
  mov       r12d, PAIRS                                         ; load the number of pairs
.main_Add:
  mov       al, [rbx]                                           ; load the first number
  add       al, [rbx+1]                                         ; add the second one
  setc      [Flags]                                             ; store the carry flag
  setz      [Flags+1]                                           ; store the zero flag
  sets      [Flags+2]                                           ; store the sign flag
  seto      [Flags+3]                                           ; store the overflow flag
  movzx     r13d, al                                            ; keep the sum
.main_Show:
  lea       rcx, [Text_Sum]                                     ; load address of the line
  movzx     edx, byte [rbx]                                     ; load the first number
  movzx     r8d, byte [rbx+1]                                   ; load the second number
  mov       r9d, r13d                                           ; load the sum
  call      printf                                              ; show it
  lea       rcx, [Text_Flags]                                   ; load address of the line
  movzx     edx, byte [Flags]                                   ; load the carry flag
  movzx     r8d, byte [Flags+1]                                 ; load the zero flag
  call      printf                                              ; show it
  lea       rcx, [Text_More]                                    ; load address of the line
  movzx     edx, byte [Flags+2]                                 ; load the sign flag
  movzx     r8d, byte [Flags+3]                                 ; load the overflow flag
  call      printf                                              ; show it
  add       rbx, 2                                              ; go to the next pair
  dec       r12d                                                ; count down
  jnz       .main_Add                                           ; repeat for all pairs
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
