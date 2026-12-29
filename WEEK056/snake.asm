;
; FILE: snake.asm
;
; DESCRIPTION:
; Solution: a snake made of a chain.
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

struc Part                                                      ; one part of the snake
.next:
  resq      1                                                   ; address of the next part, or 0
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
First:
  dq        0                                                   ; address of the first node, or 0
Form:
  db        "%d,%d ", 0                                         ; column and row
Moves:
  db        "ddsf", 0                                           ; steps, f means food
Last_Move:
  db        'd'                                                 ; direction of the last step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a new part in front of the snake.
;
; @details The old head becomes the second part.
;
; @param   ecx  the column
; @param   edx  the row
; @retval  None
;
Add_Head:
.Add_Head_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the column
  mov       r12d, edx                                           ; keep the row
  mov       ecx, Part_size                                      ; load the size of one part
  call      malloc                                              ; ask for a room
  mov       [rax+Part.x], ebx                                   ; store the column
  mov       [rax+Part.y], r12d                                  ; store the row
  mov       r10, [First]                                        ; load address of the old head
  mov       [rax+Part.next], r10                                ; it comes behind the new one
  mov       [First], rax                                        ; this is the head now
.Add_Head_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts a new head next to the old one.
;
; @details d goes to the right, everything else goes down.
;
; @param   None
; @retval  None
;
Step:
.Step_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rax, [First]                                        ; load address of the head
  mov       ecx, [rax+Part.x]                                   ; load its column
  mov       edx, [rax+Part.y]                                   ; load its row
  cmp       byte [Last_Move], 'd'                               ; to the right?
  jne       .Step_Down                                          ; no, go down
  inc       ecx                                                 ; the next column
  jmp       .Step_Add                                           ; skip the other part
.Step_Down:
  inc       edx                                                 ; the row below
.Step_Add:
  call      Add_Head                                            ; put it in front
.Step_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Takes the last part away.
;
; @details r10 is the address of the place that points at the last part.
;
; @param   None
; @retval  None
;
Cut_Tail:
.Cut_Tail_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r10, [First]                                        ; begin with the first address
.Cut_Tail_Next:
  mov       rax, [r10]                                          ; load address of the part
  cmp       qword [rax+Part.next], 0                            ; is it the last one?
  je        .Cut_Tail_Cut                                       ; yes, take it away
  lea       r10, [rax+Part.next]                                ; go to the next address
  jmp       .Cut_Tail_Next                                      ; look again
.Cut_Tail_Cut:
  mov       qword [r10], 0                                      ; the snake ends before it
  mov       rcx, rax                                            ; load address of the part
  call      free                                                ; give its room back
.Cut_Tail_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shows all parts, the head first.
;
; @details It follows the addresses until one is 0.
;
; @param   None
; @retval  None
;
Show_Snake:
.Show_Snake_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, [First]                                        ; begin with the head
.Show_Snake_Next:
  mov       edx, [rbx+Part.x]                                   ; load the column
  mov       r8d, [rbx+Part.y]                                   ; load the row
  lea       rcx, [Form]                                         ; load address of the line
  call      printf                                              ; show it
  mov       rbx, [rbx+Part.next]                                ; go to the next part
  cmp       rbx, 0                                              ; is this the end?
  jne       .Show_Snake_Next                                    ; no, go on
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Snake_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves a snake and shows it after each step.
;
; @details A step puts a new head in front and takes the tail away.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 1                                              ; column of the tail
  mov       edx, 1                                              ; row of the tail
  call      Add_Head                                            ; first part
  mov       ecx, 2                                              ; column of the next part
  mov       edx, 1                                              ; the same row
  call      Add_Head                                            ; second part
  mov       ecx, 3                                              ; column of the head
  mov       edx, 1                                              ; the same row
  call      Add_Head                                            ; third part
  call      Show_Snake                                          ; show it
  xor       ebx, ebx                                            ; begin with step 0
.main_Next:
  lea       rax, [Moves]                                        ; load address of the steps
  movzx     r12d, byte [rax+rbx]                                ; load one step
  inc       ebx                                                 ; go to the next one
  cmp       r12d, 0                                             ; is this the end?
  je        .main_Pop_Registers                                 ; yes, stop
  cmp       r12d, 'f'                                           ; is it food?
  je        .main_Eat                                           ; then the snake keeps its tail
  mov       [Last_Move], r12b                                   ; keep the direction
  call      Step                                                ; put a new head in front
  call      Cut_Tail                                            ; take the tail away
  jmp       .main_Show                                          ; show it
.main_Eat:
  call      Step                                                ; put a new head in front
.main_Show:
  call      Show_Snake                                          ; show the snake
  jmp       .main_Next                                          ; read the next step
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
