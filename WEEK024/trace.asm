;
; FILE: trace.asm
;
; DESCRIPTION:
; Exercise: trace this program on paper.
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
  dd        5                                                   ; first number
Right:
  dd        8                                                   ; second number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves numbers between registers and memory.
;
; @details Two of the columns are places in memory.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       eax, [Left]                                         ; load
  add       eax, [Right]                                        ; add
  mov       [Left], eax                                         ; store
  mov       ecx, [Left]                                         ; load
  sub       [Right], ecx                                        ; subtract in memory
  mov       eax, [Right]                                        ; load
  neg       eax                                                 ; turn the sign around
  add       eax, [Left]                                         ; add
  ret                                                           ; return to Windows
