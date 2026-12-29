;
; FILE: factorial.asm
;
; DESCRIPTION:
; A function that calls itself.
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
Text:
  db        "%d! = %d", 10, 0                                   ; line for one result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies all numbers from 1 to n.
;
; @details It calls itself with n - 1 until n is 1.
;
; @param   ecx  n
; @retval  eax  the product
;
Factorial:
.Factorial_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep n
  mov       eax, 1                                              ; the answer for 1
  cmp       ebx, 1                                              ; is it the smallest case?
  jle       .Factorial_Pop_Registers                            ; yes, return at once
.Factorial_Smaller:
  lea       ecx, [rbx-1]                                        ; load n - 1
  call      Factorial                                           ; solve the smaller task
  imul      eax, ebx                                            ; multiply its answer by n
.Factorial_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first six factorials.
;
; @details ebx counts from 1 to 6.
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
  mov       ecx, ebx                                            ; load the number
  call      Factorial                                           ; calculate
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  mov       r8d, eax                                            ; load the result
  call      printf                                              ; show it
  inc       ebx                                                 ; count
  cmp       ebx, 6                                              ; compare with the last one
  jle       .main_Next                                          ; repeat for all six
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
