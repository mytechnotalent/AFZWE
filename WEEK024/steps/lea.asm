;
; FILE: lea.asm
;
; DESCRIPTION:
; Shows step by step what lea does.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Table:
  dd        10, 20, 30                                          ; three numbers in a row

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   A few steps to watch in the debugger.
;
; @details Go through them one at a time and look at the registers.
;
; @param   None
; @retval  eax  does not matter here
;
main:
.main_Steps:
  lea       rcx, [Table]                                        ; load the address of the table
  mov       eax, [rcx]                                          ; load the first number
  lea       rdx, [rcx+8]                                        ; calculate another address
  mov       eax, [rdx]                                          ; load the third number
  mov       ecx, 5                                              ; load a number
  lea       eax, [rcx+rcx*4]                                    ; calculate 5 * 5
  ret                                                           ; return to Windows
