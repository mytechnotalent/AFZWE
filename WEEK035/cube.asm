;
; FILE: cube.asm
;
; DESCRIPTION:
; Solution: a number times itself, three times.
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
; @brief   Multiplies a number by itself two times.
;
; @details It touches no other register.
;
; @param   ecx  the number
; @retval  eax  the product
;
Cube:
.Cube_Calculate:
  mov       eax, ecx                                            ; copy the number
  imul      eax, ecx                                            ; the square
  imul      eax, ecx                                            ; the cube
  ret                                                           ; return to caller

;
; @brief   Calculates 5 times 5 times 5.
;
; @details The result goes straight to Windows.
;
; @param   None
; @retval  eax  the number 125
;
main:
.main_Start:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 5                                              ; load the number
  call      Cube                                                ; calculate
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
