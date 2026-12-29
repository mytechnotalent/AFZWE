;
; FILE: nowhere.asm
;
; DESCRIPTION:
; Exercise: this program crashes. Why?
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
  dd        77                                                  ; a number in memory

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads a number at a wrong address.
;
; @details rcx should hold the address of Number.
;
; @param   None
; @retval  eax  should be 77
;
main:
.main_Start:
  xor       ecx, ecx                                            ; clear ecx
  mov       eax, [rcx]                                          ; read the number
  ret                                                           ; return to Windows
