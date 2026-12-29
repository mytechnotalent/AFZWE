;
; FILE: change.asm
;
; DESCRIPTION:
; Solution: counts the coins for some money.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MONEY                         equ 93                            ; cents to give back

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "quarters %d  cents %d", 10, 0                      ; line for the coins

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Divides the money by 25.
;
; @details What is left over is paid in cents.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, MONEY                                          ; load the money
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 25                                             ; load the value of a quarter
  div       ecx                                                 ; divide
  mov       r8d, edx                                            ; load the cents
  mov       edx, eax                                            ; load the quarters
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
