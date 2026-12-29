;
; FILE: five.asm
;
; DESCRIPTION:
; Solution: a function with five numbers.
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
; @brief   Adds five numbers.
;
; @details Windows decides where the fifth one lies.
;
; @param   the five places of the convention
; @retval  eax  the sum
;
Add_Five:
.Add_Five_Calculate:
  mov       eax, ecx                                            ; first number
  add       eax, edx                                            ; second number
  add       eax, r8d                                            ; third number
  add       eax, r9d                                            ; fourth number
  add       eax, [rsp+40]                                       ; fifth number, on the stack
  ret                                                           ; return to caller

;
; @brief   Adds 1 + 2 + 3 + 4 + 5.
;
; @details The result goes straight to Windows.
;
; @param   None
; @retval  eax  the number 15
;
main:
.main_Start:
  sub       rsp, 40                                             ; 32 bytes and the fifth place
  mov       ecx, 1                                              ; first number
  mov       edx, 2                                              ; second number
  mov       r8d, 3                                              ; third number
  mov       r9d, 4                                              ; fourth number
  mov       qword [rsp+32], 5                                   ; fifth number
  call      Add_Five                                            ; add them
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
