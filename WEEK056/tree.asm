;
; FILE: tree.asm
;
; DESCRIPTION:
; A tree that keeps its numbers in order.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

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
Form:
  db        "%d ", 0                                            ; one number
Numbers:
  dd        50, 30, 80, 20, 40, 90, 70                          ; seven numbers
Text:
  db        "found %d after %d questions", 10, 0                ; line for a search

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
; @brief   Shows a tree from the smallest to the largest number.
;
; @details First the left side, then the node, then the right side.
;
; @param   rcx  address of the node, or 0
; @retval  None
;
Show_Tree:
.Show_Tree_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  cmp       rbx, 0                                              ; is there nothing?
  je        .Show_Tree_Pop_Registers                            ; then there is nothing to do
  mov       rcx, [rbx+Node.left]                                ; load the smaller side
  call      Show_Tree                                           ; show all of it
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+Node.number]                              ; load the number
  call      printf                                              ; show it
  mov       rcx, [rbx+Node.right]                               ; load the larger side
  call      Show_Tree                                           ; show all of it
.Show_Tree_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Searches a number in the tree.
;
; @details Every question throws one side away.
;
; @param   ecx  the number
; @retval  eax  1 if it is there, r10d  how many questions
;
Find_Node:
.Find_Node_Start:
  mov       r11, [Root]                                         ; begin at the root
  xor       r10d, r10d                                          ; no question yet
  xor       eax, eax                                            ; expect that it is not there
.Find_Node_Look:
  cmp       r11, 0                                              ; is this the end?
  je        .Find_Node_Done                                     ; yes, it is not there
  inc       r10d                                                ; count the question
  cmp       ecx, [r11+Node.number]                              ; compare both numbers
  je        .Find_Node_Yes                                      ; found
  jl        .Find_Node_Left                                     ; it must be on the smaller side
  mov       r11, [r11+Node.right]                               ; go to the larger side
  jmp       .Find_Node_Look                                     ; look again
.Find_Node_Left:
  mov       r11, [r11+Node.left]                                ; go to the smaller side
  jmp       .Find_Node_Look                                     ; look again
.Find_Node_Yes:
  mov       eax, 1                                              ; it is there
.Find_Node_Done:
  ret                                                           ; return to caller

;
; @brief   Builds a tree, shows it and searches 40.
;
; @details The numbers come in without any order.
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
  cmp       ebx, 7                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Show:
  mov       rcx, [Root]                                         ; load address of the top
  call      Show_Tree                                           ; show everything
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
  mov       ecx, 40                                             ; load the number
  call      Find_Node                                           ; search it
  mov       edx, eax                                            ; load the answer
  mov       r8d, r10d                                           ; load the questions
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
