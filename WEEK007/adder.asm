;
; FILE: adder.asm
;
; DESCRIPTION:
; Adds two numbers bit by bit, like the wires in the processor.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

FIRST                         equ 42                            ; first number
SECOND                        equ 23                            ; second number
BEHIND_BYTE                   equ 256                           ; place behind the last bit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d + %d = %d", 10, 0                               ; line for the numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds two bytes with AND, OR and XOR.
;
; @details r13d collects the sum, r14d is the carry, r15d is the value of the place.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, FIRST                                          ; load the first number
  mov       r12d, SECOND                                        ; load the second number
  xor       r13d, r13d                                          ; the sum is 0
  xor       r14d, r14d                                          ; no carry yet
  mov       r15d, 1                                             ; begin at the last place
.main_Half:
  mov       eax, ebx                                            ; copy the first number
  and       eax, 1                                              ; keep its last bit
  mov       ecx, r12d                                           ; copy the second number
  and       ecx, 1                                              ; keep its last bit
  mov       edx, eax                                            ; copy the first bit
  xor       edx, ecx                                            ; first XOR gate
  and       eax, ecx                                            ; first AND gate
.main_Full:
  mov       ecx, edx                                            ; copy the result of the XOR gate
  xor       edx, r14d                                           ; second XOR gate, the sum bit
  and       ecx, r14d                                           ; second AND gate
  or        eax, ecx                                            ; the OR gate makes the new carry
  mov       r14d, eax                                           ; keep it for the next place
  imul      edx, r15d                                           ; give the bit its value
  or        r13d, edx                                           ; put it into the sum
.main_Next:
  shr       ebx, 1                                              ; next bit of the first number
  shr       r12d, 1                                             ; next bit of the second number
  shl       r15d, 1                                             ; the next place is worth double
  cmp       r15d, BEHIND_BYTE                                   ; compare with the end
  jne       .main_Half                                          ; repeat for all eight bits
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, FIRST                                          ; load the first number
  mov       r8d, SECOND                                         ; load the second number
  mov       r9d, r13d                                           ; load the sum
  call      printf                                              ; show them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
