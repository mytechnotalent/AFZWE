;
; FILE: broken.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should give 5 to Windows.
;
; @details The room is never released.
;
; @param   None
; @retval  eax  should be 5
;
main:
.main_Start:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 16                                             ; make room
  mov       qword [rbp-8], 5                                    ; store a number
  mov       qword [rbp-16], 0                                   ; store another number
  mov       eax, [rbp-8]                                        ; load the first number
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to Windows
