;
; FILE: fixed.asm
;
; DESCRIPTION:
; Solution: the repaired program.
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
; @brief   Calculates 12 - 2.
;
; @details The middle field for sub is 101.
;
; @param   None
; @retval  eax  the number 10
;
main:
.main_Start:
  db        0xB8, 0x0C, 0x00, 0x00, 0x00                        ; mov eax, 12
  db        0x83, 0xE8, 0x02                                    ; sub eax, 2
  db        0xC3                                                ; ret
