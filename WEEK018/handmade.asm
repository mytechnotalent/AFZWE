;
; FILE: handmade.asm
;
; DESCRIPTION:
; Solution: 20 + 30 - 8, written in bytes.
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
; @brief   Calculates 20 + 30 - 8.
;
; @details There is no mnemonic in this program.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  db        0xB8, 0x14, 0x00, 0x00, 0x00                        ; mov eax, 20
  db        0x83, 0xC0, 0x1E                                    ; add eax, 30
  db        0x83, 0xE8, 0x08                                    ; sub eax, 8
  db        0xC3                                                ; ret
