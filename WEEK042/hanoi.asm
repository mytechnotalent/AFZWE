;
; FILE: hanoi.asm
;
; DESCRIPTION:
; Moves a tower from one place to another.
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
  db        "disk %d from %c to %c", 10, 0                      ; line for one move

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a tower of n disks.
;
; @details First the smaller tower goes away, then the largest disk, then it returns.
;
; @param   ecx  n
; @param   edx  from
; @param   r8d  to
; @param   r9d  the third place
; @retval  None
;
Move_Tower:
.Move_Tower_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep n
  mov       r12d, edx                                           ; keep the start
  mov       r13d, r8d                                           ; keep the goal
  mov       r14d, r9d                                           ; keep the third place
  cmp       ebx, 0                                              ; is there no disk?
  je        .Move_Tower_Pop_Registers                           ; then there is nothing to do
.Move_Tower_Away:
  lea       ecx, [rbx-1]                                        ; all without the largest disk
  mov       edx, r12d                                           ; from the start
  mov       r8d, r14d                                           ; to the third place
  mov       r9d, r13d                                           ; the goal is free to use
  call      Move_Tower                                          ; solve the smaller task
.Move_Tower_Disk:
  mov       edx, ebx                                            ; load the number of the disk
  mov       r8d, r12d                                           ; load the start
  mov       r9d, r13d                                           ; load the goal
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show the move
.Move_Tower_Back:
  lea       ecx, [rbx-1]                                        ; the smaller tower again
  mov       edx, r14d                                           ; from the third place
  mov       r8d, r13d                                           ; to the goal
  mov       r9d, r12d                                           ; the start is free to use
  call      Move_Tower                                          ; solve the smaller task
.Move_Tower_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves three disks from A to C.
;
; @details It needs seven moves.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 3                                              ; three disks
  mov       edx, 'A'                                            ; from A
  mov       r8d, 'C'                                            ; to C
  mov       r9d, 'B'                                            ; B is the third place
  call      Move_Tower                                          ; begin
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
