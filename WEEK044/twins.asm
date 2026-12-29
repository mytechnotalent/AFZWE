;
; FILE: twins.asm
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
; @brief   Should calculate 10 + 8 + 6 + 4 + 2.
;
; @details It has two mistakes. The first one hides the second one.
;
; @param   None
; @retval  eax  should be 30
;
main:
.main_Start:
  mov       ecx, 10                                             ; begin with 10
.main_Next:
  xor       eax, eax                                            ; nothing is added yet
  add       eax, ecx                                            ; add the number
  dec       ecx                                                 ; go to the next even number
  jnz       .main_Next                                          ; repeat until it is 0
  ret                                                           ; return to Windows
