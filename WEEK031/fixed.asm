;
; FILE: fixed.asm
;
; DESCRIPTION:
; Solution: the repaired program.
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
; @brief   Gives 1 if it is colder than 5 degrees.
;
; @details Temperatures have a sign, so jl is right.
;
; @param   None
; @retval  eax  the number 1
;
main:
.main_Start:
  mov       ecx, -3                                             ; load the temperature
  mov       eax, 1                                              ; expect that it is cold
  cmp       ecx, 5                                              ; compare with the limit
  jl        .main_Done                                          ; branch if it is less
  mov       eax, 0                                              ; it is not cold
.main_Done:
  ret                                                           ; return to Windows
