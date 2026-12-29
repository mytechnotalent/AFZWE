;
; FILE: decode.asm
;
; DESCRIPTION:
; Exercise: which instructions are these bytes?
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
; @brief   Runs four instructions without their names.
;
; @details Take the bytes apart with chapter 14.
;
; @param   None
; @retval  eax  a number for you to find
;
main:
.main_Start:
  db        0xBB, 0x0A, 0x00, 0x00, 0x00                        ; first instruction
  db        0x83, 0xC3, 0x05                                    ; second instruction
  db        0x89, 0xD8                                          ; third instruction
  db        0xC3                                                ; fourth instruction
