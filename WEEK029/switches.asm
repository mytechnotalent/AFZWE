;
; FILE: switches.asm
;
; DESCRIPTION:
; Solution: sets, turns and clears single bits.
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
; @brief   Changes four switches in one number.
;
; @details Every mask has exactly one bit.
;
; @param   None
; @retval  eax  the number 33
;
main:
.main_Start:
  xor       eax, eax                                            ; all switches are off
  or        eax, 1                                              ; turn bit 0 on
  or        eax, 4                                              ; turn bit 2 on
  or        eax, 32                                             ; turn bit 5 on
  xor       eax, 4                                              ; turn bit 2 around
  ret                                                           ; return to Windows
