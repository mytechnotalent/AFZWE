;
; FILE: js.asm
;
; DESCRIPTION:
; Shows step by step what js does.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

global main                                                     ; let the linker see main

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
  mov       eax, 5                                              ; load the health
  sub       eax, 3                                              ; a small hit
  js        .main_Dead                                          ; not below 0, so it goes on
  sub       eax, 9                                              ; a hard hit
  js        .main_Dead                                          ; below 0, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Dead:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
