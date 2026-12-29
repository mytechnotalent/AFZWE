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
; @brief   Gives the distance from 10 to 30.
;
; @details First subtract, then turn the sign around.
;
; @param   None
; @retval  eax  the number 20
;
main:
.main_Start:
  mov       eax, 10                                             ; load the first place
  mov       ecx, 30                                             ; load the second place
  sub       eax, ecx                                            ; subtract the second place
  neg       eax                                                 ; turn the sign around
  ret                                                           ; return to Windows
