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
; @brief   Writes to parts of registers.
;
; @details Write all numbers in hex.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       eax, 0x11223344                                     ; load four bytes
  mov       al, 0x55                                            ; change bits 0 to 7
  mov       ah, 0x66                                            ; change bits 8 to 15
  mov       ax, 7                                               ; change bits 0 to 15
  mov       ecx, 0xFFFFFFFF                                     ; set all bits
  mov       cl, al                                              ; copy one byte
  movzx     eax, cl                                             ; copy it and clear the rest
  ret                                                           ; return to Windows
