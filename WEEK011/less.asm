;
; FILE: less.asm
;
; DESCRIPTION:
; Solution: the tiny processor learns the instruction LESS.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

STOP                          equ 0                             ; instruction: stop
LOAD                          equ 1                             ; order: load the box
PLUS                          equ 2                             ; order: add to the box
LESS                          equ 3                             ; order: subtract from the box

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Program:
  db        LOAD, 100                                           ; health at the start
  db        LESS, 35                                            ; the player is hit
  db        PLUS, 20                                            ; the player finds medicine
  db        LESS, 35                                            ; the player is hit again
  db        STOP, 0                                             ; stop
Text:
  db        "place %d  instruction %d  box %d", 10, 0           ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fetches, decodes and executes until the instruction STOP.
;
; @details rbx is the place in the program, r12d is the only box, r13d is the instruction.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin at place 0
  xor       r12d, r12d                                          ; the box holds 0
.main_Fetch:
  lea       rax, [Program]                                      ; load address of the program
  movzx     r13d, byte [rax+rbx]                                ; fetch the instruction
  movzx     ecx, byte [rax+rbx+1]                               ; fetch its number
.main_Decode:
  cmp       r13d, STOP                                          ; is it STOP?
  je        .main_Pop_Registers                                 ; branch if it is
  cmp       r13d, LOAD                                          ; is it LOAD?
  je        .main_Load                                          ; branch if it is
  cmp       r13d, LESS                                          ; is it LESS?
  je        .main_Less                                          ; branch if it is
.main_Plus:
  add       r12d, ecx                                           ; execute PLUS
  jmp       .main_Show                                          ; go on
.main_Load:
  mov       r12d, ecx                                           ; execute LOAD
  jmp       .main_Show                                          ; go on
.main_Less:
  sub       r12d, ecx                                           ; execute LESS
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the place
  mov       r8d, r13d                                           ; load the instruction
  mov       r9d, r12d                                           ; load the box
  call      printf                                              ; show them
  add       ebx, 2                                              ; go to the next instruction
  jmp       .main_Fetch                                         ; repeat
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
