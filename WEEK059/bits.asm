;
; FILE: bits.asm
;
; DESCRIPTION:
; Cuts three numbers with a point into their parts.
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
Numbers:
  dd        1.0, -2.5, 0.1                                      ; three numbers with a point
Text:
  db        "%08X  sign %d  exponent %3d  ", 0                  ; first part of a line
Text_Rest:
  db        "fraction %06X", 10, 0                              ; second part of a line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the bits of three floats.
;
; @details 1 bit for the sign, 8 for the exponent, 23 for the fraction.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Numbers]                                      ; load address of the list
  mov       r12d, [rax+rbx*4]                                   ; load the bits, not the number
  mov       edx, r12d                                           ; load all bits
  mov       r8d, r12d                                           ; load them again
  shr       r8d, 31                                             ; keep only the sign
  mov       r9d, r12d                                           ; load them again
  shr       r9d, 23                                             ; move the exponent to the right
  and       r9d, 0xFF                                           ; keep its 8 bits
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Text_Rest]                                    ; load address of the line
  mov       edx, r12d                                           ; load all bits
  and       edx, 0x7FFFFF                                       ; keep the lowest 23 bits
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next number
  cmp       ebx, 3                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
