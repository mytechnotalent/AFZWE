;
; FILE: height.asm
;
; DESCRIPTION:
; Solution: how high is a tree?
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Node                                                      ; one part of the tree
.left:
  resq      1                                                   ; address of the smaller side, or 0
.right:
  resq      1                                                   ; address of the larger side, or 0
.number:
  resd      1                                                   ; what it holds
  alignb    8                                                   ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Root:
  dq        0                                                   ; address of the top node, or 0
Numbers:
  dd        50, 30, 80, 20, 40, 90, 70, 10                      ; eight numbers
Text:
  db        "height %d", 10, 0                                  ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number into the tree.
;
; @details r12 is the address of the place where the next address stands.
;
; @param   ecx  the number
; @retval  None
;
Add_Node:
.Add_Node_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  lea       r12, [Root]                                         ; begin at the root
.Add_Node_Look:
  mov       rax, [r12]                                          ; load address of the node
  cmp       rax, 0                                              ; is this place free?
  je        .Add_Node_Make                                      ; yes, the number belongs here
  lea       r12, [rax+Node.left]                                ; expect the smaller side
  cmp       ebx, [rax+Node.number]                              ; compare both numbers
  jl        .Add_Node_Look                                      ; it is smaller, go there
  lea       r12, [rax+Node.right]                               ; take the larger side
  jmp       .Add_Node_Look                                      ; look again
.Add_Node_Make:
  mov       ecx, Node_size                                      ; load the size of one node
  call      malloc                                              ; ask for a room
  mov       qword [rax+Node.left], 0                            ; nothing on the smaller side
  mov       qword [rax+Node.right], 0                           ; nothing on the larger side
  mov       [rax+Node.number], ebx                              ; store the number
  mov       [r12], rax                                          ; hang it into the tree
.Add_Node_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Counts the floors of a tree.
;
; @details It is one more than the higher one of both sides.
;
; @param   rcx  address of the node, or 0
; @retval  eax  the height
;
Height:
.Height_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  xor       eax, eax                                            ; the height of nothing
  cmp       rbx, 0                                              ; is there nothing?
  je        .Height_Pop_Registers                               ; then return 0
  mov       rcx, [rbx+Node.left]                                ; load the smaller side
  call      Height                                              ; measure it
  mov       r12d, eax                                           ; keep it
  mov       rcx, [rbx+Node.right]                               ; load the larger side
  call      Height                                              ; measure it
  cmp       eax, r12d                                           ; which one is higher?
  cmovl     eax, r12d                                           ; take the higher one
  inc       eax                                                 ; and this floor
.Height_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Builds a tree and measures it.
;
; @details The height of nothing is 0.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Numbers]                                      ; load address of the list
  mov       ecx, [rax+rbx*4]                                    ; load one number
  call      Add_Node                                            ; put it into the tree
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 8                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Show:
  mov       rcx, [Root]                                         ; load address of the top
  call      Height                                              ; measure
  mov       edx, eax                                            ; load the answer
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
