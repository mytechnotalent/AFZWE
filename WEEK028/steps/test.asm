;
; FILE: test.asm
;
; DESCRIPTION:
; Shows step by step what test does.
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
  mov       eax, 0b00000101                                     ; blue and red
  test      eax, 0b00000100                                     ; is bit 2 on?
  test      eax, 0b00000010                                     ; is bit 1 on?
  mov       ecx, 0                                              ; nothing
  test      ecx, ecx                                            ; is it 0?
  ret                                                           ; return to Windows
