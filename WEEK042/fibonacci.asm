;
; FILE: fibonacci.asm
;
; DESCRIPTION:
; Counts how much work a careless recursion makes.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

N                             equ 20                            ; which number of the row

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "number %d is %d, with %d calls", 10, 0             ; line for the result

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Calls:
  resd      1                                                   ; how often the function was called

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Each number is the sum of the two before it.
;
; @details It asks for the same numbers again and again.
;
; @param   ecx  n
; @retval  eax  number n of the row
;
Fibonacci:
.Fibonacci_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  inc       dword [Calls]                                       ; count this call
  mov       ebx, ecx                                            ; keep n
  mov       eax, ebx                                            ; the answer for 0 and 1
  cmp       ebx, 1                                              ; is it one of them?
  jle       .Fibonacci_Pop_Registers                            ; yes, return at once
  lea       ecx, [rbx-1]                                        ; load n - 1
  call      Fibonacci                                           ; ask for the number before
  mov       r12d, eax                                           ; keep it
  lea       ecx, [rbx-2]                                        ; load n - 2
  call      Fibonacci                                           ; ask for the one before that
  add       eax, r12d                                           ; add both
.Fibonacci_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows one number of the row and the work for it.
;
; @details A loop needs only 20 additions for the same result.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, N                                              ; load the number
  call      Fibonacci                                           ; calculate
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, N                                              ; load the number
  mov       r8d, eax                                            ; load the result
  mov       r9d, [Calls]                                        ; load the count
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
