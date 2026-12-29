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
; @brief   Should round 200 down to a multiple of 64.
;
; @details NASM finds nothing wrong here.
;
; @param   None
; @retval  eax  should be 192
;
main:
.main_Start:
  mov       eax, 200                                            ; load the place
  and       eax, 63                                             ; round it down
  ret                                                           ; return to Windows
