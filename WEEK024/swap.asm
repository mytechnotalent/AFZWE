;
; FILE: swap.asm
;
; DESCRIPTION:
; Solution: swaps two numbers in memory.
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
Left:
  dd        7                                                   ; first number
Right:
  dd        9                                                   ; second number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Swaps two numbers in memory.
;
; @details Two registers hold both numbers at the same time.
;
; @param   None
; @retval  eax  the new first number, 9
;
main:
.main_Start:
  mov       eax, [Left]                                         ; load the first number
  mov       ecx, [Right]                                        ; load the second number
  mov       [Left], ecx                                         ; store the second one in front
  mov       [Right], eax                                        ; store the first one behind
  mov       eax, [Left]                                         ; load the new first number
  ret                                                           ; return to Windows
