;
; FILE: shl.asm
;
; DESCRIPTION:
; Shows step by step what shl does.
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
  mov       eax, 0b00000101                                     ; 5
  shl       eax, 1                                              ; move by 1 place
  shl       eax, 3                                              ; move by 3 places
  shl       eax, 26                                             ; push the highest bit out
  ret                                                           ; return to Windows
