;
; FILE: call.asm
;
; DESCRIPTION:
; Shows step by step what call and ret do.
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
  mov       ecx, 5                                              ; load the number for the function
  call      Double                                              ; go to the function
  add       eax, 1                                              ; go on here afterwards
  ret                                                           ; return to Windows

;
; @brief   Doubles a number.
;
; @details Needs no memory of its own.
;
; @param   ecx  the number
; @retval  eax  twice the number
;
Double:
.Double_Steps:
  lea       eax, [rcx+rcx]                                      ; calculate twice the number
  ret                                                           ; return to the caller
