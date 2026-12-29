;
; FILE: shield.asm
;
; DESCRIPTION:
; Subtracts damage, but never goes below 0.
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
; @brief   Gives the health after a hit to Windows.
;
; @details Without the jump the result would be -15.
;
; @param   None
; @retval  eax  the health
;
main:
.main_Start:
  mov       eax, 20                                             ; load the health
  sub       eax, 35                                             ; subtract the damage
  jns       .main_Done                                          ; branch if it is not below 0
  mov       eax, 0                                              ; stop at 0
.main_Done:
  ret                                                           ; return to Windows
