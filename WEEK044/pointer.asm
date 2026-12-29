;
; FILE: pointer.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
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
Lives:
  dd        5                                                   ; lives of the player
Where:
  dq        Lives                                               ; address of the lives

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should load the lives over their address.
;
; @details It crashes.
;
; @param   None
; @retval  eax  should be 5
;
main:
.main_Start:
  mov       ecx, [Where]                                        ; load the address of the lives
  mov       eax, [rcx]                                          ; load the lives
  ret                                                           ; return to Windows
