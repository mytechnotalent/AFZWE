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
; @brief   Should calculate 100 - 35 + 25.
;
; @details NASM finds nothing wrong here.
;
; @param   None
; @retval  eax  should be 90
;
main:
.main_Start:
  mov       eax, 100                                            ; load the health
  mov       ecx, 35                                             ; load the damage
  sub       ecx, eax                                            ; subtract the damage
  add       eax, 25                                             ; add the medicine
  ret                                                           ; return to Windows
