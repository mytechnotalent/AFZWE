;
; FILE: reverse.asm
;
; DESCRIPTION:
; Solution: turns a list around.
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
Numbers:
  dd        1, 2, 3, 4, 5, 6                                    ; six numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows all numbers of a list in one line.
;
; @details It ends the line, too.
;
; @param   rcx  address of the list
; @param   edx  how many numbers
; @retval  None
;
Show_List:
.Show_List_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  mov       r12d, edx                                           ; keep the count
  mov       r13d, 0                                             ; begin with number 0
.Show_List_Next:
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+r13*4]                                    ; load one number
  call      printf                                              ; show it
  inc       r13d                                                ; go to the next one
  cmp       r13d, r12d                                          ; compare with the count
  jl        .Show_List_Next                                     ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_List_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Swaps the first number with the last one, and so on.
;
; @details It stops when both sides meet.
;
; @param   rcx  address of the list
; @param   edx  how many numbers
; @retval  None
;
Reverse:
.Reverse_Start:
  xor       r10d, r10d                                          ; the left side begins at 0
  lea       r11d, [rdx-1]                                       ; the right side begins at the end
.Reverse_Next:
  cmp       r10d, r11d                                          ; have they met?
  jge       .Reverse_Done                                       ; yes, stop
  mov       eax, [rcx+r10*4]                                    ; load the left number
  mov       edx, [rcx+r11*4]                                    ; load the right number
  mov       [rcx+r10*4], edx                                    ; store it on the left
  mov       [rcx+r11*4], eax                                    ; store the other on the right
  inc       r10d                                                ; the left side goes on
  dec       r11d                                                ; the right side comes back
  jmp       .Reverse_Next                                       ; look again
.Reverse_Done:
  ret                                                           ; return to caller

;
; @brief   Turns six numbers around.
;
; @details Two numbers walk towards each other.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Reverse                                             ; turn it around
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
