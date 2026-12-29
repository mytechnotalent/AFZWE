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
; @brief   Gives 100 to Windows.
;
; @details movzx also clears the old number.
;
; @param   None
; @retval  eax  the number 100
;
main:
.main_Start:
  mov       eax, 0x500                                          ; an old number is in eax
  mov       cl, 100                                             ; load a small number
  movzx     eax, cl                                             ; copy it and clear the rest
  ret                                                           ; return to Windows
