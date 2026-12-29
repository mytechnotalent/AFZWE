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
; @brief   Should calculate 12 - 2.
;
; @details One byte is wrong.
;
; @param   None
; @retval  eax  should be 10
;
main:
.main_Start:
  db        0xB8, 0x0C, 0x00, 0x00, 0x00                        ; mov eax, 12
  db        0x83, 0xC0, 0x02                                    ; sub eax, 2
  db        0xC3                                                ; ret
