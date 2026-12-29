;
; FILE: half.asm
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
; @brief   Should halve the speed -8 and add 10.
;
; @details It gives a gigantic number.
;
; @param   None
; @retval  eax  should be 6
;
main:
.main_Start:
  mov       eax, -8                                             ; load the speed
  shr       eax, 1                                              ; halve it
  add       eax, 10                                             ; add the place
  ret                                                           ; return to Windows
