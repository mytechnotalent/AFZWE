;
; FILE: highest4.asm
;
; DESCRIPTION:
; Solution: the highest of eight numbers.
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
  align     16                                                  ; begin at a multiple of 16
Numbers:
  dd        3.0, 9.0, 4.0, 1.0                                  ; first four
  dd        7.0, 2.0, 8.0, 5.0                                  ; last four
Text:
  db        "%.2f", 10, 0                                       ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Searches with maxps.
;
; @details Eight become four, four become two, two become one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movaps    xmm0, [Numbers]                                     ; load the first four
  maxps     xmm0, [Numbers+16]                                  ; the higher one of each pair
  movhlps   xmm1, xmm0                                          ; copy the upper two down
  maxps     xmm0, xmm1                                          ; the higher one of each pair
  movaps    xmm1, xmm0                                          ; copy both
  shufps    xmm1, xmm1, 1                                       ; bring the second one down
  maxss     xmm0, xmm1                                          ; the higher one of both
.main_Show:
  cvtss2sd  xmm1, xmm0                                          ; make it a number with 64 bits
  movq      rdx, xmm1                                           ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
