;
; FILE: gaps.asm
;
; DESCRIPTION:
; Exercise: this program has gaps in the book.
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
; @brief   Calculates 6 * 7 + 6 with two places in a frame.
;
; @details The first number is used two times.
;
; @param   None
; @retval  eax  the number 48
;
main:
.main_Start:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 16                                             ; make room
  mov       dword [rbp-4], 6                                    ; store the first number
  mov       dword [rbp-8], 7                                    ; store the second number
  mov       eax, [rbp-4]                                        ; load the first number
  imul      eax, [rbp-8]                                        ; multiply by the second one
  add       eax, [rbp-4]                                        ; add the first one
  leave                                                         ; release the room and pop rbp
  ret                                                           ; return to Windows
