;
; FILE: chain.asm
;
; DESCRIPTION:
; A chain of numbers on the heap.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

struc Node                                                      ; one part of the chain
.next:
  resq      1                                                   ; address of the next one, or 0
.number:
  resd      1                                                   ; what it holds
  alignb    8                                                   ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
First:
  dq        0                                                   ; address of the first node, or 0
Form:
  db        "%d ", 0                                            ; one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number in front of the chain.
;
; @details Nothing has to be moved. Only two addresses change.
;
; @param   ecx  the number
; @retval  None
;
Add_Front:
.Add_Front_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       ecx, Node_size                                      ; load the size of one node
  call      malloc                                              ; ask for a room
  mov       [rax+Node.number], ebx                              ; store the number
  mov       r10, [First]                                        ; load address of the old first one
  mov       [rax+Node.next], r10                                ; it comes behind the new one
  mov       [First], rax                                        ; the new one is the first now
.Add_Front_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows all numbers of the chain.
;
; @details It follows the addresses until one is 0.
;
; @param   None
; @retval  None
;
Show_Chain:
.Show_Chain_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, [First]                                        ; begin with the first node
.Show_Chain_Next:
  cmp       rbx, 0                                              ; is this the end?
  je        .Show_Chain_Done                                    ; yes, stop
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+Node.number]                              ; load the number
  call      printf                                              ; show it
  mov       rbx, [rbx+Node.next]                                ; go to the next node
  jmp       .Show_Chain_Next                                    ; repeat
.Show_Chain_Done:
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Chain_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Takes a number out of the chain.
;
; @details r12 is the address of the place that points at the node.
;
; @param   ecx  the number
; @retval  None
;
Remove:
.Remove_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [First]                                        ; begin with the first address
.Remove_Look:
  mov       rbx, [r12]                                          ; load address of the node
  cmp       rbx, 0                                              ; is this the end?
  je        .Remove_Pop_Registers                               ; yes, the number is not here
  cmp       [rbx+Node.number], ecx                              ; is it the right one?
  je        .Remove_Cut                                         ; yes, take it out
  lea       r12, [rbx+Node.next]                                ; go to the next address
  jmp       .Remove_Look                                        ; look again
.Remove_Cut:
  mov       rax, [rbx+Node.next]                                ; load what comes behind it
  mov       [r12], rax                                          ; the chain goes on there
  mov       rcx, rbx                                            ; load address of the node
  call      free                                                ; give its room back
.Remove_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Builds a chain and takes one number out.
;
; @details The last number that comes in is the first one in the chain.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 20                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 30                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 40                                             ; load the number
  call      Add_Front                                           ; put it in front
  call      Show_Chain                                          ; show the chain
  mov       ecx, 20                                             ; load the number
  call      Remove                                              ; take it out
  call      Show_Chain                                          ; show it again
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
