;
; FILE: counting.asm
;
; DESCRIPTION:
; Solution: sorts dice throws without a comparison.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%d ", 0                                            ; one number
Throws:
  dd        3, 6, 1, 3, 2, 6, 3, 5                              ; eight throws

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Sides:
  resd      7                                                   ; counters for the sides 0 to 6

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts how often each side came.
;
; @details There are only six different numbers. So counting is enough.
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
  lea       r12, [Throws]                                       ; load address of the throws
  lea       r13, [Sides]                                        ; load address of the counters
  xor       ebx, ebx                                            ; begin with throw 0
.main_Count:
  mov       eax, [r12+rbx*4]                                    ; load one throw
  inc       dword [r13+rax*4]                                   ; count this side
  inc       ebx                                                 ; go to the next throw
  cmp       ebx, 8                                              ; compare with the count
  jl        .main_Count                                         ; repeat for all
  mov       ebx, 1                                              ; begin with side 1
.main_Side:
  cmp       dword [r13+rbx*4], 0                                ; is one of this side left?
  je        .main_Skip                                          ; no, go to the next side
  dec       dword [r13+rbx*4]                                   ; take one
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, ebx                                            ; load the side
  call      printf                                              ; show it
  jmp       .main_Side                                          ; look again
.main_Skip:
  inc       ebx                                                 ; go to the next side
  cmp       ebx, 6                                              ; compare with the last one
  jle       .main_Side                                          ; repeat for all sides
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
