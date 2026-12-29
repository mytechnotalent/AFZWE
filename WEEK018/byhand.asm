;
; FILE: byhand.asm
;
; DESCRIPTION:
; A program without a single mnemonic. The bytes were made by hand.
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
; @brief   Gives 42 to Windows.
;
; @details NASM only copies these bytes into the file. The processor does the rest.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  db        0xB8, 0x28, 0x00, 0x00, 0x00                        ; mov eax, 40
  db        0x83, 0xC0, 0x02                                    ; add eax, 2
  db        0xC3                                                ; ret
