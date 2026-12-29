;
; FILE: cmovl.asm
;
; DESCRIPTION:
; Shows step by step what cmovl does.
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
  mov       eax, 3                                              ; load a number
  mov       ecx, 100                                            ; the old value
  mov       edx, 200                                            ; the value to copy
  cmp       eax, 1                                              ; compare
  cmovl     ecx, edx                                            ; not true, nothing happens
  cmp       eax, 8                                              ; compare with another number
  cmovl     ecx, edx                                            ; true, so it copies
  ret                                                           ; return to Windows
