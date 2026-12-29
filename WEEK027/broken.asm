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
; @brief   Should give the average of 10, 20 and 60.
;
; @details NASM finds nothing wrong here.
;
; @param   None
; @retval  eax  should be 30
;
main:
.main_Start:
  mov       eax, 10                                             ; load the first number
  mov       ecx, 20                                             ; load the second number
  mov       edx, 60                                             ; load the third number
  add       eax, ecx                                            ; add the second number
  add       eax, edx                                            ; add the third number
  mov       ecx, 3                                              ; three numbers
  div       ecx                                                 ; divide the sum
  ret                                                           ; return to Windows
