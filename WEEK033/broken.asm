;
; FILE: broken.asm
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
; @brief   Should give 7 to Windows.
;
; @details The numbers are right, but the way home is lost.
;
; @param   None
; @retval  eax  should be 7
;
main:
.main_Start:
  mov       eax, 7                                              ; load a number
  push      rax                                                 ; keep it safe
  mov       ecx, 3                                              ; do something else
  add       ecx, eax                                            ; and something more
  ret                                                           ; return to Windows
