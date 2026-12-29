;
; FILE: cmovns.asm
;
; DESCRIPTION:
; Shows step by step what cmovns does.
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
  mov       eax, 4                                              ; load a number
  mov       ecx, eax                                            ; keep a copy
  neg       ecx                                                 ; turn its sign around
  cmovns    eax, ecx                                            ; below 0, nothing happens
  mov       eax, -4                                             ; load a number below 0
  mov       ecx, eax                                            ; keep a copy
  neg       ecx                                                 ; turn its sign around
  cmovns    eax, ecx                                            ; not below 0, so it copies
  ret                                                           ; return to Windows
