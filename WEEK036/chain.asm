;
; FILE: chain.asm
;
; DESCRIPTION:
; Follows the frames from function to function.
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
  db        "frame %d begins %lld bytes below "                 ; first part of the line
  db        "the first one", 10, 0                              ; second part of the line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Goes from its own frame back to the first one.
;
; @details At rbp lies the rbp of the caller. That makes a chain.
;
; @param   r12  rbp of the first frame
; @retval  None
;
Show_Chain:
.Show_Chain_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  push      rbx                                                 ; push rbx to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rbp                                            ; begin with this frame
  mov       r13d, 3                                             ; it is number 3
.Show_Chain_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       r8, r12                                             ; load the first frame
  sub       r8, rbx                                             ; how far below is this one?
  mov       edx, r13d                                           ; load its number
  call      printf                                              ; show both
  mov       rbx, [rbx]                                          ; go to the frame of the caller
  dec       r13d                                                ; it has a smaller number
  jnz       .Show_Chain_Next                                    ; repeat for all three
.Show_Chain_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Only makes a frame with 32 bytes and calls on.
;
; @details The frame of Show_Chain will lie below it.
;
; @param   r12  rbp of the first frame
; @retval  None
;
Middle:
.Middle_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 32                                             ; make room
.Middle_Call:
  call      Show_Chain                                          ; show all frames
.Middle_Pop_Registers:
  leave                                                         ; release the room and pop rbp
  ret                                                           ; return to caller

;
; @brief   Makes the first frame.
;
; @details r12 keeps its rbp.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; make room, 48 bytes with r12
  mov       r12, rbp                                            ; keep the first frame
.main_Call:
  call      Middle                                              ; go one step deeper
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to Windows
