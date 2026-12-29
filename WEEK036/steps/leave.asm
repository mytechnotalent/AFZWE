;
; FILE: leave.asm
;
; DESCRIPTION:
; Shows step by step what leave does.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   A few steps to watch in the debugger.
;
; @details Go through them one at a time and look at the registers.
;
; @param   None
; @retval  eax  does not matter here
;
main:
.main_Steps:
  push      rbp                                                 ; keep the frame of the caller
  mov       rbp, rsp                                            ; our frame begins here
  sub       rsp, 32                                             ; make room
  leave                                                         ; take the frame down
  ret                                                           ; return to Windows
