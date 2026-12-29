;
; FILE: twoways.asm
;
; DESCRIPTION:
; Compares the same bits in two ways.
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
Text_Signed:
  db        "with a sign:     %d", 10, 0                        ; line for the first answer
Text_Unsigned:
  db        "without a sign:  %d", 10, 0                        ; line for the second answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks if -1 is less than 1, with jl and with jb.
;
; @details The answer is 1 for yes and 0 for no.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, -1                                             ; load the first number
.main_Signed:
  mov       r12d, 1                                             ; expect yes
  cmp       ebx, 1                                              ; compare both numbers
  jl        .main_Show_Signed                                   ; branch if less, with a sign
  mov       r12d, 0                                             ; the answer is no
.main_Show_Signed:
  lea       rcx, [Text_Signed]                                  ; load address of the line
  mov       edx, r12d                                           ; load the answer
  call      printf                                              ; show it
.main_Unsigned:
  mov       r12d, 1                                             ; expect yes
  cmp       ebx, 1                                              ; compare both numbers
  jb        .main_Show_Unsigned                                 ; branch if below, without a sign
  mov       r12d, 0                                             ; the answer is no
.main_Show_Unsigned:
  lea       rcx, [Text_Unsigned]                                ; load address of the line
  mov       edx, r12d                                           ; load the answer
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
