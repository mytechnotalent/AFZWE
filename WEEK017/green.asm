;
; FILE: green.asm
;
; DESCRIPTION:
; Solution: takes the green part out of a color.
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
; @brief   Gives the green part of a color to Windows.
;
; @details Green lies in bits 8 to 15.
;
; @param   None
; @retval  eax  the green part
;
main:
.main_Start:
  mov       ecx, 0x20A0C0                                       ; load the color
  movzx     eax, ch                                             ; copy green and clear the rest
  ret                                                           ; return to Windows
