;
; FILE: fence.asm
;
; DESCRIPTION:
; Solution: how long is a fence around a yard?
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
; @brief   Adds all sides of a yard with 12 and 9 meters.
;
; @details Two sides are added, and then everything is doubled.
;
; @param   None
; @retval  eax  the length, 42
;
main:
.main_Start:
  mov       eax, 12                                             ; load the long side
  add       eax, 9                                              ; add the short side
  add       eax, eax                                            ; double it for the other two
  ret                                                           ; return to Windows
