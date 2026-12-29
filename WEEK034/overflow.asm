;
; FILE: overflow.asm
;
; DESCRIPTION:
; Fills the stack until it is full. It crashes on purpose.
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
; @brief   Pushes the same number without end.
;
; @details At some point there is no memory left below rsp.
;
; @param   None
; @retval  None
;
main:
.main_Next:
  push      rax                                                 ; put 8 bytes on the stack
  jmp       .main_Next                                          ; and again, without end
