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
; @brief   Should give the distance from 10 to 30.
;
; @details NASM finds nothing wrong here.
;
; @param   None
; @retval  eax  should be 20
;
main:
.main_Start:
  mov       eax, 10                                             ; load the first place
  mov       ecx, 30                                             ; load the second place
  neg       eax                                                 ; turn the sign around
  sub       eax, ecx                                            ; subtract the second place
  ret                                                           ; return to Windows
