;
; FILE: trace.asm
;
; DESCRIPTION:
; Exercise: trace this program on paper.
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
; @brief   Widens a byte in two ways.
;
; @details Write the numbers in decimal.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       al, -3                                              ; load a byte
  movzx     ecx, al                                             ; fill up with zeros
  movsx     edx, al                                             ; fill up with the sign
  neg       edx                                                 ; turn the sign around
  mov       eax, ecx                                            ; copy the first number
  sub       eax, edx                                            ; subtract the second number
  ret                                                           ; return to Windows
