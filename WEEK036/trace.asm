;
; FILE: trace.asm
;
; DESCRIPTION:
; Exercise: trace this program on paper.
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
; @brief   Uses a frame with two places.
;
; @details rsp is 0x2008 at the start.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 16                                             ; make room
  mov       dword [rbp-4], 9                                    ; store a number
  mov       eax, [rbp-4]                                        ; load it
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to Windows
