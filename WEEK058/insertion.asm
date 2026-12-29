;
; FILE: insertion.asm
;
; DESCRIPTION:
; Sorts like a hand of cards.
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
  dd        50, 20, 80, 10, 60, 30                              ; six numbers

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
; @brief   Puts one number at its place among the numbers before it.
;
; @details Larger numbers move one place back.
;
; @param   rcx  address of the list
; @param   edx  index of the number
; @retval  None
;
Put_In:
.Put_In_Start:
  mov       r10d, edx                                           ; begin at its own place
  mov       eax, [rcx+r10*4]                                    ; take the number out
.Put_In_Look:
  cmp       r10d, 0                                             ; is this the front?
  je        .Put_In_Store                                       ; yes, put it here
  mov       r11d, [rcx+r10*4-4]                                 ; load the one before
  cmp       r11d, eax                                           ; is it larger?
  jle       .Put_In_Store                                       ; no, put the number here
  mov       [rcx+r10*4], r11d                                   ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Put_In_Look                                        ; look again
.Put_In_Store:
  mov       [rcx+r10*4], eax                                    ; put the number down
  ret                                                           ; return to caller

;
; @brief   Sorts six numbers and shows every round.
;
; @details In front of number r14d everything is sorted already.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r14d, 1                                             ; one card alone is always sorted
.main_Next:
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, r14d                                           ; load the number of the card
  call      Put_In                                              ; put it at its place
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
  inc       r14d                                                ; go to the next card
  cmp       r14d, 6                                             ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  ret                                                           ; return to Windows
