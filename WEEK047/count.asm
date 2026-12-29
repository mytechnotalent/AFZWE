;
; FILE: count.asm
;
; DESCRIPTION:
; Solution: how many scores are good enough?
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
Scores:
  dd        70, 20, 90, 40, 60                                  ; five scores
Text:
  db        "%d", 10, 0                                         ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the scores of 50 and more.
;
; @details r12d counts, ecx is the number of the score.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Scores]                                       ; load address of the list
  xor       r12d, r12d                                          ; nothing is counted yet
  xor       ecx, ecx                                            ; begin with number 0
.main_Next:
  cmp       dword [rbx+rcx*4], 50                               ; is the score good enough?
  jl        .main_Skip                                          ; no, go on
  inc       r12d                                                ; count it
.main_Skip:
  inc       ecx                                                 ; go to the next one
  cmp       ecx, 5                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Show:
  mov       edx, r12d                                           ; load the count
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
