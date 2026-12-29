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
; @brief   Moves bits around.
;
; @details Write all numbers in binary.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       eax, 0b1101                                         ; load some bits
  shl       eax, 2                                              ; move them
  or        eax, 3                                              ; set bits
  mov       ecx, eax                                            ; copy them
  and       ecx, 0x0F                                           ; keep some
  xor       eax, ecx                                            ; turn some around
  shr       eax, 4                                              ; move them back
  ret                                                           ; return to Windows
