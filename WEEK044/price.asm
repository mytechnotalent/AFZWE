;
; FILE: price.asm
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
; @brief   Should calculate 3 times 250 cents.
;
; @details The machine shows 238 cents.
;
; @param   None
; @retval  eax  should be 750
;
main:
.main_Start:
  mov       al, 250                                             ; load the price
  mov       cl, 3                                               ; load how many
  mul       cl                                                  ; multiply
  movzx     eax, al                                             ; copy the result
  ret                                                           ; return to Windows
