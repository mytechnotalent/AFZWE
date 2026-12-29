;
; FILE: fixed.asm
;
; DESCRIPTION:
; Solution: the repaired program.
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
; @brief   Gives 5 to Windows.
;
; @details leave releases the room before it pops rbp.
;
; @param   None
; @retval  eax  the number 5
;
main:
.main_Start:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 16                                             ; make room
  mov       qword [rbp-8], 5                                    ; store a number
  mov       qword [rbp-16], 0                                   ; store another number
  mov       eax, [rbp-8]                                        ; load the first number
  leave                                                         ; release the room and pop rbp
  ret                                                           ; return to Windows
