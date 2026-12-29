;
; FILE: endless.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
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
; @brief   Should count from 0 to 9 in steps of 2.
;
; @details It never ends.
;
; @param   None
; @retval  eax  should be a number
;
main:
.main_Start:
  mov       eax, 0                                              ; begin with 0
.main_Next:
  add       eax, 2                                              ; go two steps
  cmp       eax, 9                                              ; compare with the end
  jne       .main_Next                                          ; repeat until they are equal
  ret                                                           ; return to Windows
