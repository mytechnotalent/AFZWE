;
; FILE: table.asm
;
; DESCRIPTION:
; Solution: shows the seven times table.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

FACTOR                        equ 7                             ; number that is multiplied

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d x %d = %d", 10, 0                               ; line for one product

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies 7 by the numbers 1 to 10.
;
; @details ebx is the counter.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the counter
  mov       r8d, FACTOR                                         ; load the factor
  imul      r9d, ebx, FACTOR                                    ; calculate the product
  call      printf                                              ; show it
  inc       ebx                                                 ; count
  cmp       ebx, 10                                             ; compare with the last one
  jle       .main_Next                                          ; repeat for all ten
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
