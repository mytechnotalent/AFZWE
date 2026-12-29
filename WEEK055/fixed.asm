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
Node_C:
  dq        0                                                   ; the last one
  dd        3, 0                                                ; its number, and 4 free bytes
Node_B:
  dq        Node_C                                              ; C comes next
  dd        2, 0                                                ; its number
Node_A:
  dq        Node_B                                              ; B comes next
  dd        1, 0                                                ; its number
Text:
  db        "%d", 10, 0                                         ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should count the nodes of a chain.
;
; @details The chain has three nodes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rax, [Node_A]                                       ; begin with the first node
  xor       r10d, r10d                                          ; nothing is counted yet
.main_Next:
  cmp       rax, 0                                              ; is this the end?
  je        .main_Show                                          ; yes, stop
  inc       r10d                                                ; count the node
  mov       rax, [rax]                                          ; go to the next node
  jmp       .main_Next                                          ; repeat
.main_Show:
  mov       edx, r10d                                           ; load the count
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
