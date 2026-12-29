;
; FILE: seconds.asm
;
; DESCRIPTION:
; Solution: turns 3 minutes and 25 seconds into seconds.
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
; @brief   Calculates 3 times 60 plus 25.
;
; @details This is the way back from the program clock.
;
; @param   None
; @retval  eax  the number 205
;
main:
.main_Start:
  mov       eax, 3                                              ; load the minutes
  imul      eax, eax, 60                                        ; 60 seconds for each
  add       eax, 25                                             ; add the seconds
  ret                                                           ; return to Windows
