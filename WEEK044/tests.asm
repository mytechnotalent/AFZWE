;
; FILE: tests.asm
;
; DESCRIPTION:
; Tests the function Clamp with a list of examples.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; number of examples
SIZE                          equ 16                            ; bytes of one example

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Examples:
  dd        50, 0, 100, 50                                      ; a number in between
  dd        -1, 0, 100, 0                                       ; one below the lower limit
  dd        0, 0, 100, 0                                        ; exactly the lower limit
  dd        100, 0, 100, 100                                    ; exactly the upper limit
  dd        101, 0, 100, 100                                    ; one above the upper limit
Text_Bad:
  db        "Clamp(%d) gives %d", 10, 0                         ; line for a mistake
Text_Done:
  db        "%d tests, %d mistakes", 10, 0                      ; last line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   ecx  the number
; @param   edx  the lower limit
; @param   r8d  the upper limit
; @retval  eax  the number inside the limits
;
Clamp:
.Clamp_Start:
  mov       eax, ecx                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, edx                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, edx                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, r8d                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, r8d                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller

;
; @brief   Compares every result with the one that we expect.
;
; @details An example has four numbers: input, two limits and the right answer.
;
; @param   None
; @retval  eax  how many mistakes
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Examples]                                     ; load address of the first example
  mov       r12d, COUNT                                         ; load the number of examples
  mov       r13d, 0                                             ; no mistake yet
.main_Next:
  mov       ecx, [rbx]                                          ; load the input
  mov       edx, [rbx+4]                                        ; load the lower limit
  mov       r8d, [rbx+8]                                        ; load the upper limit
  call      Clamp                                               ; try it
  cmp       eax, [rbx+12]                                       ; compare with the right answer
  je        .main_Good                                          ; branch if they are equal
  inc       r13d                                                ; count the mistake
  lea       rcx, [Text_Bad]                                     ; load address of the line
  mov       edx, [rbx]                                          ; load the input
  mov       r8d, eax                                            ; load the wrong answer
  call      printf                                              ; show it
.main_Good:
  add       rbx, SIZE                                           ; go to the next example
  dec       r12d                                                ; one example less
  jnz       .main_Next                                          ; repeat for all examples
  lea       rcx, [Text_Done]                                    ; load address of the line
  mov       edx, COUNT                                          ; load the number of tests
  mov       r8d, r13d                                           ; load the mistakes
  call      printf                                              ; show it
.main_Pop_Registers:
  mov       eax, r13d                                           ; load the mistakes
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
