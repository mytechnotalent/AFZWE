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
; @brief   Should give 100 to Windows.
;
; @details NASM refuses one line.
;
; @param   None
; @retval  eax  the number 100
;
main:
.main_Start:
  mov       eax, 0x500                                          ; an old number is in eax
  mov       cl, 100                                             ; load a small number
  mov       eax, cl                                             ; copy it into eax
  ret                                                           ; return to Windows
