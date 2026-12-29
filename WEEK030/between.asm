;
; FILE: between.asm
;
; DESCRIPTION:
; Solution: is a number between 10 and 20?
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
; @brief   Gives 1 if the number is from 10 to 20, else 0.
;
; @details Both questions must be answered with yes.
;
; @param   None
; @retval  eax  1 or 0
;
main:
.main_Start:
  mov       ecx, 15                                             ; load the number
  mov       eax, 0                                              ; expect no
  cmp       ecx, 10                                             ; compare with the lower end
  jl        .main_Done                                          ; branch if it is less
  cmp       ecx, 20                                             ; compare with the upper end
  jg        .main_Done                                          ; branch if it is greater
  mov       eax, 1                                              ; both answers were yes
.main_Done:
  ret                                                           ; return to Windows
