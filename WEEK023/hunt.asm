;
; FILE: hunt.asm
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
; @brief   Should add 10, 20 and 30.
;
; @details Find the wrong line with the debugger.
;
; @param   None
; @retval  eax  should be 60
;
main:
.main_Start:
  mov       ecx, 10                                             ; load the first number
  mov       edx, 20                                             ; load the second number
  mov       r8d, 30                                             ; load the third number
  mov       eax, ecx                                            ; begin with the first number
  add       eax, edx                                            ; add the second number
  add       edx, r8d                                            ; add the third number
  ret                                                           ; return to Windows
