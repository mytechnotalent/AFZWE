;
; FILE: fall.asm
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
; @brief   Should give 10 for a number below 50, else 20.
;
; @details Two parts of the program run, but only one should.
;
; @param   None
; @retval  eax  should be 10
;
main:
.main_Start:
  mov       ecx, 30                                             ; load the number
  cmp       ecx, 50                                             ; compare with the limit
  jge       .main_Large                                         ; branch if greater or equal
.main_Small:
  mov       eax, 10                                             ; answer for a small number
.main_Large:
  mov       eax, 20                                             ; answer for a large number
  ret                                                           ; return to Windows
