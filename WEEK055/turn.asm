;
; FILE: turn.asm
;
; DESCRIPTION:
; Solution: turns a chain around.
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
; @brief   Lets every node point at the one before it.
;
; @details r10 is the node before, rax the node, r11 the node behind.
;
; @param   None
; @retval  None
;
Turn_Chain:
.Turn_Chain_Start:
  mov       rax, [First]                                        ; begin with the first node
  xor       r10d, r10d                                          ; nothing is before it
.Turn_Chain_Next:
  cmp       rax, 0                                              ; is this the end?
  je        .Turn_Chain_Done                                    ; yes, stop
  mov       r11, [rax+Node.next]                                ; keep the way forward
  mov       [rax+Node.next], r10                                ; point back
  mov       r10, rax                                            ; this one is the node before now
  mov       rax, r11                                            ; go to the next node
  jmp       .Turn_Chain_Next                                    ; repeat
.Turn_Chain_Done:
  mov       [First], r10                                        ; the last one is the first now
  ret                                                           ; return to caller

;
; @brief   Builds 3 2 1 and turns it around.
;
; @details No node is moved. Only the addresses change.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 1                                              ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 2                                              ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 3                                              ; load the number
  call      Add_Front                                           ; put it in front
  call      Show_Chain                                          ; show the chain
  call      Turn_Chain                                          ; turn it around
  call      Show_Chain                                          ; show it again
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
