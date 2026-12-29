;
; FILE: quick.asm
;
; DESCRIPTION:
; Sorts by splitting the list again and again.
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
; @brief   Sorts a part of a list.
;
; @details Small numbers go to the left, then both sides are sorted alone.
;
; @param   rcx  address of the list
; @param   edx  first index
; @param   r8d  last index
; @retval  None
;
Quick_Sort:
.Quick_Sort_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep address of the list
  mov       r12d, edx                                           ; keep the first index
  mov       r13d, r8d                                           ; keep the last index
  cmp       r12d, r13d                                          ; is there only one number?
  jge       .Quick_Sort_Pop_Registers                           ; yes, it is sorted
.Quick_Sort_Split:
  mov       eax, [rbx+r13*4]                                    ; the last number is the judge
  mov       r10d, r12d                                          ; the next small one goes here
  mov       r11d, r12d                                          ; begin with the first number
.Quick_Sort_Look:
  mov       r9d, [rbx+r11*4]                                    ; load one number
  cmp       r9d, eax                                            ; is it smaller than the judge?
  jge       .Quick_Sort_Skip                                    ; no, it may stay
  mov       r8d, [rbx+r10*4]                                    ; load the one in front
  mov       [rbx+r10*4], r9d                                    ; put the small one there
  mov       [rbx+r11*4], r8d                                    ; put the other one here
  inc       r10d                                                ; one small number more
.Quick_Sort_Skip:
  inc       r11d                                                ; go to the next number
  cmp       r11d, r13d                                          ; compare with the last index
  jl        .Quick_Sort_Look                                    ; repeat for all
  mov       r8d, [rbx+r10*4]                                    ; load the first large one
  mov       [rbx+r10*4], eax                                    ; the judge goes between both
  mov       [rbx+r13*4], r8d                                    ; the large one goes to the end
.Quick_Sort_Sides:
  mov       r14d, r10d                                          ; keep the place of the judge
  mov       rcx, rbx                                            ; load address of the list
  mov       edx, r12d                                           ; load the first index
  lea       r8d, [r14-1]                                        ; it ends before the judge
  call      Quick_Sort                                          ; sort the left side
  mov       rcx, rbx                                            ; load address of the list
  lea       edx, [r14+1]                                        ; it begins behind the judge
  mov       r8d, r13d                                           ; load the last index
  call      Quick_Sort                                          ; sort the right side
.Quick_Sort_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Sorts six numbers.
;
; @details The function calls itself for both sides.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 0                                              ; first index
  mov       r8d, 5                                              ; last index
  call      Quick_Sort                                          ; sort everything
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
