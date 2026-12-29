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
; @brief   Gives the number 1.
;
; @details It ends with ret.
;
; @param   None
; @retval  eax  the number 1
;
One:
.One_Load:
  mov       eax, 1                                              ; load 1
  ret                                                           ; return to caller

;
; @brief   Gives the number 2.
;
; @details It lies in memory directly behind One.
;
; @param   None
; @retval  eax  the number 2
;
Two:
.Two_Load:
  mov       eax, 2                                              ; load 2
  ret                                                           ; return to caller

;
; @brief   Asks for the number 1.
;
; @details The function returns before it reaches Two.
;
; @param   None
; @retval  eax  the number 1
;
main:
.main_Start:
  sub       rsp, 40                                             ; reserve space on the stack
  call      One                                                 ; ask for 1
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
