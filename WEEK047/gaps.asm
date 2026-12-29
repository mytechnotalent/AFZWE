;
; FILE: gaps.asm
;
; DESCRIPTION:
; Exercise: this program has gaps in the book.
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
Steps:
  dw        120, 80, 200                                        ; three walks in steps
Text:
  db        "%d", 10, 0                                         ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds three walks.
;
; @details Each number is a word.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Steps]                                        ; load address of the list
  xor       eax, eax                                            ; nothing is added yet
  xor       ecx, ecx                                            ; begin with number 0
.main_Next:
  movzx     edx, word [rbx+rcx*2]                               ; load one walk
  add       eax, edx                                            ; add it
  inc       ecx                                                 ; go to the next one
  cmp       ecx, 3                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Show:
  mov       edx, eax                                            ; load the sum
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
