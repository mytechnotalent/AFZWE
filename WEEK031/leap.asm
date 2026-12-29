;
; FILE: leap.asm
;
; DESCRIPTION:
; Solution: has a year 366 days?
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
; @brief   Gives 1 for a leap year, else 0.
;
; @details Every 4 years, not every 100, but every 400.
;
; @param   None
; @retval  eax  1 or 0
;
main:
.main_Start:
  mov       r8d, 2028                                           ; load the year
  mov       r9d, 0                                              ; expect no
.main_Four:
  test      r8d, 3                                              ; can it be divided by 4?
  jnz       .main_Done                                          ; no, it is a normal year
.main_Hundred:
  mov       eax, r8d                                            ; load the year
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 100                                            ; load the divisor
  div       ecx                                                 ; divide by 100
  mov       r9d, 1                                              ; expect yes
  cmp       edx, 0                                              ; is nothing left over?
  jne       .main_Done                                          ; something is, a leap year
.main_Four_Hundred:
  test      eax, 3                                              ; can the hundreds be divided by 4?
  jz        .main_Done                                          ; yes, it is a leap year
  mov       r9d, 0                                              ; no, it is a normal year
.main_Done:
  mov       eax, r9d                                            ; load the answer
  ret                                                           ; return to Windows
