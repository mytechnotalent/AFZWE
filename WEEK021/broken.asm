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
; @brief   Should give 1, because 255 + 1 does not fit into a byte.
;
; @details NASM finds nothing wrong here.
;
; @param   None
; @retval  eax  should be 1
;
main:
.main_Start:
  mov       cl, 255                                             ; load the largest byte
  xor       eax, eax                                            ; clear the answer
  inc       cl                                                  ; add 1
  setc      al                                                  ; 1 if it did not fit
  ret                                                           ; return to Windows
