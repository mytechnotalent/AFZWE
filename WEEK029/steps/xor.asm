;
; FILE: xor.asm
;
; DESCRIPTION:
; Shows step by step what xor does.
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
  mov       eax, 0b00000101                                     ; bits 0 and 2 are on
  xor       eax, 0b00000001                                     ; turn bit 0 around
  xor       eax, 0b00000001                                     ; and around again
  xor       eax, eax                                            ; equal bits always give 0
  ret                                                           ; return to Windows
