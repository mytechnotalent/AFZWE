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

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 3.
;
; @details It is called by Outer.
;
; @param   ecx  a number
; @retval  ecx  the number plus 3
;
Inner:
.Inner_Calculate:
  add       ecx, 3                                              ; add 3
  ret                                                           ; return to caller

;
; @brief   Calls Inner and doubles the result.
;
; @details Two return addresses are on the stack while Inner runs.
;
; @param   ecx  a number
; @retval  ecx  the new number
;
Outer:
.Outer_Calculate:
  call      Inner                                               ; add 3
  add       ecx, ecx                                            ; double it
  ret                                                           ; return to caller

;
; @brief   Calls Outer two times.
;
; @details Follow the processor with your finger.
;
; @param   None
; @retval  eax  the last number
;
main:
.main_Start:
  mov       ecx, 1                                              ; begin with 1
  call      Outer                                               ; first call
  call      Outer                                               ; second call
  mov       eax, ecx                                            ; load the answer
  ret                                                           ; return to Windows
