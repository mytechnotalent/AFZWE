;
; FILE: hail.asm
;
; DESCRIPTION:
; A loop that nobody fully understands.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

START                         equ 6                             ; first number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d ", 0                                            ; one number
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Halves even numbers. Odd numbers times 3, plus 1.
;
; @details It ends at 1. Nobody has proved that this always happens.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, START                                          ; load the first number
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show it
  cmp       ebx, 1                                              ; is it 1?
  je        .main_Done                                          ; yes, that is the end
  test      ebx, 1                                              ; look at the lowest bit
  jnz       .main_Odd                                           ; branch if it is odd
.main_Even:
  shr       ebx, 1                                              ; divide by 2
  jmp       .main_Next                                          ; go on with the new number
.main_Odd:
  lea       ebx, [rbx+rbx*2+1]                                  ; times 3, plus 1
  jmp       .main_Next                                          ; go on with the new number
.main_Done:
  lea       rcx, [Text_End]                                     ; load address of the new line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
