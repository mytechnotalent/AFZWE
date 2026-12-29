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

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Bonus:
  dd        1.5                                                 ; a number with a point
Lives:
  dd        3                                                   ; a whole number
Text:
  db        "%.2f", 10, 0                                       ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should add 1.5 and 3.
;
; @details The sum should be 4.5.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm0, [Bonus]                                       ; load the bonus
  cvtsi2ss  xmm1, dword [Lives]                                 ; 3 becomes 3.0
  addss     xmm0, xmm1                                          ; add them
.main_Show:
  cvtss2sd  xmm1, xmm0                                          ; make it a number with 64 bits
  movq      rdx, xmm1                                           ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
