;
; FILE: latch.asm
;
; DESCRIPTION:
; One bit of memory, built from NAND gates.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

STEPS                         equ 4                             ; number of steps

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Inputs:
  db        1, 1                                                ; data 1, write on
  db        0, 0                                                ; data 0, write off
  db        0, 1                                                ; data 0, write on
  db        1, 0                                                ; data 1, write off
Text:
  db        "data %d  write %d  kept %d", 10, 0                 ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Works like a NAND gate.
;
; @details The result is 0 only if both inputs are 1.
;
; @param   eax  first bit
; @param   ecx  second bit
; @retval  eax  result
;
Nand:
.Nand_Start:
  and       eax, ecx                                            ; 1 only if both are 1
  xor       eax, 1                                              ; turn it around
  ret                                                           ; return to caller

;
; @brief   Writes to a bit and reads it back.
;
; @details r13d is the kept bit, r14d is its opposite. Each of them holds the other one.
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
  lea       rbx, [Inputs]                                       ; load address of the inputs
  mov       r12d, STEPS                                         ; load the number of steps
  xor       r13d, r13d                                          ; the kept bit is 0
  mov       r14d, 1                                             ; its opposite is 1
.main_Set:
  movzx     eax, byte [rbx]                                     ; load data
  movzx     ecx, byte [rbx+1]                                   ; load write
  call      Nand                                                ; 0 only if a 1 must be written
  mov       r15d, eax                                           ; keep it
  movzx     eax, byte [rbx]                                     ; load data
  xor       eax, 1                                              ; turn it around
  call      Nand                                                ; 0 only if a 0 must be written
  mov       edx, eax                                            ; keep it
.main_Loop:
  mov       eax, r15d                                           ; load the signal for 1
  mov       ecx, r14d                                           ; load the opposite bit
  call      Nand                                                ; first gate of the loop
  mov       r13d, eax                                           ; it is the kept bit
  mov       ecx, edx                                            ; load the signal for 0
  call      Nand                                                ; second gate of the loop
  mov       r14d, eax                                           ; it is the opposite bit
  mov       eax, r15d                                           ; load the signal for 1
  mov       ecx, r14d                                           ; load the new opposite bit
  call      Nand                                                ; the first gate sees the change
  mov       r13d, eax                                           ; now the bit is calm
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  movzx     r8d, byte [rbx+1]                                   ; load write
  movzx     edx, byte [rbx]                                     ; load data
  mov       r9d, r13d                                           ; load the kept bit
  call      printf                                              ; show them
  add       rbx, 2                                              ; go to the next step
  dec       r12d                                                ; count down
  jnz       .main_Set                                           ; repeat for all steps
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
