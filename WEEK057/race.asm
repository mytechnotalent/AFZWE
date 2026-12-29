;
; FILE: race.asm
;
; DESCRIPTION:
; Counts the comparisons of two ways to sort.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Counts:
  dd        100, 1000, 10000                                    ; three sizes
Text:
  db        "%5d numbers: insertion %8d, quick %6d", 10, 0      ; line
Compared:
  dd        0                                                   ; how many comparisons were made

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Numbers:
  resd      10000                                               ; room for the largest list

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fills the list with numbers that look like chance.
;
; @details The seed is always 1, so the numbers are always the same.
;
; @param   ecx  how many
; @retval  None
;
Fill:
.Fill_Start:
  mov       eax, 1                                              ; begin with the seed 1
  lea       r10, [Numbers]                                      ; load address of the list
  xor       r11d, r11d                                          ; begin with number 0
.Fill_Next:
  imul      eax, eax, 1103515245                                ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       edx, eax                                            ; copy the number
  shr       edx, 16                                             ; take the upper bits
  mov       [r10+r11*4], edx                                    ; store them
  inc       r11d                                                ; go to the next one
  cmp       r11d, ecx                                           ; compare with the count
  jl        .Fill_Next                                          ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Sorts like a hand of cards.
;
; @details Every comparison of two numbers is counted.
;
; @param   rcx  address of the list
; @param   edx  how many
; @retval  None
;
Insertion_Sort:
.Insertion_Sort_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 1                                              ; begin with the second number
.Insertion_Sort_Next:
  mov       r10d, ebx                                           ; begin at its own place
  mov       eax, [rcx+r10*4]                                    ; take the number out
.Insertion_Sort_Look:
  cmp       r10d, 0                                             ; is this the front?
  je        .Insertion_Sort_Store                               ; yes, put it here
  inc       dword [Compared]                                    ; count the comparison
  mov       r11d, [rcx+r10*4-4]                                 ; load the one before
  cmp       r11d, eax                                           ; is it larger?
  jle       .Insertion_Sort_Store                               ; no, put the number here
  mov       [rcx+r10*4], r11d                                   ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Insertion_Sort_Look                                ; look again
.Insertion_Sort_Store:
  mov       [rcx+r10*4], eax                                    ; put the number down
  inc       ebx                                                 ; go to the next number
  cmp       ebx, edx                                            ; compare with the count
  jl        .Insertion_Sort_Next                                ; repeat for all
.Insertion_Sort_Pop_Registers:
  add       rsp, 32                                             ; release the stack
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
  inc       dword [Compared]                                    ; count the comparison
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
; @brief   Sorts lists with three sizes in both ways.
;
; @details Both ways get exactly the same numbers.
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
  xor       r12d, r12d                                          ; begin with size 0
.main_Next:
  lea       rax, [Counts]                                       ; load address of the sizes
  mov       ebx, [rax+r12*4]                                    ; load one size
  mov       ecx, ebx                                            ; load it as the parameter
  call      Fill                                                ; make the numbers
  mov       dword [Compared], 0                                 ; begin to count
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, ebx                                            ; load the count
  call      Insertion_Sort                                      ; sort slowly
  mov       r13d, [Compared]                                    ; keep the count
  mov       ecx, ebx                                            ; load the size
  call      Fill                                                ; make the same numbers again
  mov       dword [Compared], 0                                 ; begin to count
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 0                                              ; first index
  lea       r8d, [rbx-1]                                        ; last index
  call      Quick_Sort                                          ; sort fast
  mov       edx, ebx                                            ; load the size
  mov       r8d, r13d                                           ; load the first count
  mov       r9d, [Compared]                                     ; load the second count
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       r12d                                                ; go to the next size
  cmp       r12d, 3                                             ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
