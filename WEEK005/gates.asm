;
; FILE: gates.asm
;
; DESCRIPTION:
; Builds AND, OR and XOR from nothing but NAND gates.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Title:
  db        "a  b  nand and  or   xor", 10, 0                   ; names of the columns
Text_Inputs:
  db        "%d  %d  ", 0                                       ; the two inputs
Text_Bit:
  db        "%d    ", 0                                         ; one result
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Works like a NAND gate.
;
; @details The result is 0 only if both inputs are 1.
;
; @param   eax  first bit
; @param   ecx  second bit
; @retval  eax  result
;
Nand:
.Nand_Start:
  and       eax, ecx                                            ; 1 only if both are 1
  xor       eax, 1                                              ; turn it around
  ret                                                           ; return to caller

;
; @brief   Shows one result.
;
; @details None
;
; @param   eax  bit
; @retval  None
;
Show:
.Show_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       edx, eax                                            ; load the bit
  lea       rcx, [Text_Bit]                                     ; load address of the text
  call      printf                                              ; show it
.Show_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shows the results of four gates for all inputs.
;
; @details ebx is input a, r12d is input b, r13d is the result of the first gate.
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
  lea       rcx, [Text_Title]                                   ; load address of the names
  call      printf                                              ; show them
  xor       ebx, ebx                                            ; a is 0
  xor       r12d, r12d                                          ; b is 0
.main_Inputs:
  lea       rcx, [Text_Inputs]                                  ; load address of the text
  mov       edx, ebx                                            ; load a
  mov       r8d, r12d                                           ; load b
  call      printf                                              ; show both
.main_Nand:
  mov       eax, ebx                                            ; load a
  mov       ecx, r12d                                           ; load b
  call      Nand                                                ; one gate
  mov       r13d, eax                                           ; keep the result
  call      Show                                                ; show it
.main_And:
  mov       eax, r13d                                           ; load the result of NAND
  mov       ecx, r13d                                           ; load it again
  call      Nand                                                ; a second gate turns it around
  call      Show                                                ; show it
.main_Or:
  mov       eax, ebx                                            ; load a
  mov       ecx, ebx                                            ; load a again
  call      Nand                                                ; turn a around
  mov       edx, eax                                            ; keep it
  mov       eax, r12d                                           ; load b
  mov       ecx, r12d                                           ; load b again
  call      Nand                                                ; turn b around
  mov       ecx, edx                                            ; load the turned a
  call      Nand                                                ; the third gate makes OR
  call      Show                                                ; show it
.main_Xor:
  mov       eax, ebx                                            ; load a
  mov       ecx, r13d                                           ; load the result of NAND
  call      Nand                                                ; second gate
  mov       edx, eax                                            ; keep it
  mov       eax, r12d                                           ; load b
  mov       ecx, r13d                                           ; load the result of NAND
  call      Nand                                                ; third gate
  mov       ecx, edx                                            ; load the second result
  call      Nand                                                ; the fourth gate makes XOR
  call      Show                                                ; show it
.main_Next:
  lea       rcx, [Text_End]                                     ; load address of the new line
  call      printf                                              ; show it
  xor       r12d, 1                                             ; change b
  jnz       .main_Inputs                                        ; repeat if b is 1 now
  xor       ebx, 1                                              ; change a
  jnz       .main_Inputs                                        ; repeat if a is 1 now
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
