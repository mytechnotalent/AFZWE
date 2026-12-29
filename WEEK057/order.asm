;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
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
Pair:
  dd        9, 4                                                ; two numbers
Text:
  db        "%d %d", 10, 0                                      ; line for both

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts two numbers in the right order.
;
; @details rbx is the address of the pair.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Pair]                                         ; load address of the pair
  mov       eax, [rbx]                                          ; load the first number
  mov       ecx, [rbx+4]                                        ; load the second number
  cmp       eax, ecx                                            ; compare both
  jle       .main_Show                                          ; they are in order already
  mov       [rbx], ecx                                          ; the smaller one goes first
  mov       [rbx+4], eax                                        ; the larger one goes second
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [rbx]                                          ; load the first number
  mov       r8d, [rbx+4]                                        ; load the second number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
