;
; FILE: power.asm
;
; DESCRIPTION:
; Solution: 3 to the power of 4.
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
; @brief   Multiplies a number by itself again and again.
;
; @details b to the power of n is b times b to the power of n - 1.
;
; @param   ecx  b
; @param   edx  n
; @retval  eax  the result
;
Power:
.Power_Start:
  mov       eax, 1                                              ; the answer for n = 0
  cmp       edx, 0                                              ; is it the smallest case?
  je        .Power_Done                                         ; yes, return at once
  dec       edx                                                 ; load n - 1
  call      Power                                               ; solve the smaller task
  imul      eax, ecx                                            ; multiply once more
.Power_Done:
  ret                                                           ; return to caller

;
; @brief   Calculates 3 times 3 times 3 times 3.
;
; @details ecx never changes, so nothing must be kept.
;
; @param   None
; @retval  eax  the number 81
;
main:
.main_Start:
  mov       ecx, 3                                              ; load b
  mov       edx, 4                                              ; load n
  call      Power                                               ; calculate
  ret                                                           ; return to Windows
