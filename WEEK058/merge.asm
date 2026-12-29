;
; FILE: merge.asm
;
; DESCRIPTION:
; Solution: makes one sorted list out of two.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

END                           equ 0x7FFFFFFF                    ; larger than every number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%d ", 0                                            ; one number
First:
  dd        10, 40, 70, END                                     ; first sorted list
Second:
  dd        20, 30, 80, END                                     ; second sorted list

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Numbers:
  resd      6                                                   ; room for the result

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
; @brief   Merges two lists with three numbers each.
;
; @details A very large number marks the end of each list.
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
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [First]                                        ; load address of the first list
  lea       r13, [Second]                                       ; load address of the second list
  lea       r14, [Numbers]                                      ; load address of the result
  mov       ebx, 6                                              ; six numbers in total
.main_Next:
  mov       eax, [r12]                                          ; load the front of the first list
  mov       ecx, [r13]                                          ; load the front of the second one
  cmp       eax, ecx                                            ; which one is smaller?
  jg        .main_Second                                        ; it is the second one
  mov       [r14], eax                                          ; take the first one
  add       r12, 4                                              ; go on in the first list
  jmp       .main_Taken                                         ; skip the other part
.main_Second:
  mov       [r14], ecx                                          ; take the second one
  add       r13, 4                                              ; go on in the second list
.main_Taken:
  add       r14, 4                                              ; go on in the result
  dec       ebx                                                 ; one number less
  jnz       .main_Next                                          ; repeat for all
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
