;
; FILE: apart.asm
;
; DESCRIPTION:
; Solution: how far are two numbers apart?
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
; @brief   Subtracts two numbers and removes the sign.
;
; @details The order of the two numbers does not matter.
;
; @param   ecx  the first number
; @param   edx  the second number
; @retval  eax  the distance
;
Distance:
.Distance_Calculate:
  mov       eax, ecx                                            ; copy the first number
  sub       eax, edx                                            ; subtract the second one
  jns       .Distance_Done                                      ; branch if it is not below 0
  neg       eax                                                 ; remove the sign
.Distance_Done:
  ret                                                           ; return to caller

;
; @brief   Measures from 10 to 30.
;
; @details The first number is smaller, so the sign must go.
;
; @param   None
; @retval  eax  the number 20
;
main:
.main_Start:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the first place
  mov       edx, 30                                             ; load the second place
  call      Distance                                            ; measure
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
