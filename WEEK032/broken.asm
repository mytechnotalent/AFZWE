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
; @brief   Should add the numbers 1 to 10, which is 55.
;
; @details The loop ends one round too early.
;
; @param   None
; @retval  eax  should be 55
;
main:
.main_Start:
  mov       eax, 0                                              ; nothing is added yet
  mov       ecx, 1                                              ; begin with 1
.main_Next:
  add       eax, ecx                                            ; add the counter
  inc       ecx                                                 ; count
  cmp       ecx, 10                                             ; compare with the last number
  jl        .main_Next                                          ; repeat while it is less
  ret                                                           ; return to Windows
