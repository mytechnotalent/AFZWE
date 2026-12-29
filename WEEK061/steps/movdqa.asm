;
; FILE: movdqa.asm
;
; DESCRIPTION:
; Shows step by step what movdqa, movdqu and paddd do.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     16                                                  ; movdqa needs a multiple of 16
Left:
  dd        1, 2, 3, 4                                          ; four whole numbers
Right:
  dd        10, 20, 30, 40                                      ; four more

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
  movdqa    xmm0, [Left]                                        ; load four whole numbers
  movdqu    xmm1, [Right]                                       ; load four more from any address
  paddd     xmm0, xmm1                                          ; add four dwords
  ret                                                           ; return to Windows
