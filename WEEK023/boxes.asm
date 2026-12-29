;
; FILE: boxes.asm
;
; DESCRIPTION:
; A short program to look into with the debugger.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dd        1000                                                ; a number in memory

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves some numbers.
;
; @details Nothing appears on the screen. The debugger shows everything.
;
; @param   None
; @retval  eax  the result
;
main:
.main_Start:
  mov       eax, 40                                             ; put 40 into eax
  mov       ecx, 2                                              ; put 2 into ecx
  add       eax, ecx                                            ; add both
  push      rax                                                 ; put the result on the stack
  add       [Number], eax                                       ; add it to the number in memory
  xor       eax, eax                                            ; clear eax
  pop       rax                                                 ; get the result back
  ret                                                           ; return to Windows
