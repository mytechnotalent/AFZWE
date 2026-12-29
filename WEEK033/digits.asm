;
; FILE: digits.asm
;
; DESCRIPTION:
; Shows the digits of a number in the right order.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 507                           ; number to show
BASE                          equ 10                            ; divide by this

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns a number into letters.
;
; @details Division finds the last digit first. The stack turns the order around.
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
  mov       ebx, NUMBER                                         ; load the number
  mov       r12d, BASE                                          ; load the divisor
  mov       r13d, 0                                             ; no digit is on the stack
.main_Split:
  mov       eax, ebx                                            ; load what is left
  xor       edx, edx                                            ; clear the upper half
  div       r12d                                                ; edx is the last digit
  mov       ebx, eax                                            ; keep the rest
  push      rdx                                                 ; put the digit on the stack
  inc       r13d                                                ; count it
  cmp       ebx, 0                                              ; is anything left?
  jne       .main_Split                                         ; yes, go on
.main_Show:
  pop       rcx                                                 ; take the last digit off
  add       ecx, '0'                                            ; turn it into a letter
  call      Put                                                 ; show it
  dec       r13d                                                ; one digit less
  jnz       .main_Show                                          ; repeat for all digits
.main_End:
  mov       ecx, 10                                             ; load the code for a new line
  call      Put                                                 ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows

;
; @brief   Shows one letter.
;
; @details rsp may lie anywhere, so it is rounded down first. rbp keeps the old one.
;
; @param   ecx  the letter
; @retval  None
;
Put:
.Put_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; remember where rsp is
  and       rsp, -16                                            ; round down to 16 bytes
  sub       rsp, 32                                             ; reserve space on the stack
.Put_Show:
  call      putchar                                             ; show the letter
.Put_Pop_Registers:
  mov       rsp, rbp                                            ; go back to the old place
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller
