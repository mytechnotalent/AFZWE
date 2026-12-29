;
; FILE: insert.asm
;
; DESCRIPTION:
; Puts a new score into a sorted list.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; how many scores there are

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%d ", 0                                            ; one number
Scores:
  dd        90, 70, 60, 40, 20                                  ; five scores, highest first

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
; @brief   Puts a score at its place and moves the smaller ones.
;
; @details It begins at the end. The lowest score falls out of the list.
;
; @param   rcx  address of the list
; @param   edx  the new score
; @retval  None
;
Insert:
.Insert_Start:
  mov       r10d, COUNT-1                                       ; begin with the last place
  cmp       edx, [rcx+r10*4]                                    ; is it better than the last one?
  jle       .Insert_Done                                        ; no, it does not get into the list
.Insert_Next:
  cmp       r10d, 0                                             ; is this the first place?
  je        .Insert_Store                                       ; yes, nothing is before it
  mov       eax, [rcx+r10*4-4]                                  ; load the score before this place
  cmp       eax, edx                                            ; compare it with the new one
  jge       .Insert_Store                                       ; it may stay, stop here
  mov       [rcx+r10*4], eax                                    ; move it one place back
  dec       r10d                                                ; go one place forward
  jmp       .Insert_Next                                        ; look at the next one
.Insert_Store:
  mov       [rcx+r10*4], edx                                    ; put the new score here
.Insert_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the list before and after a new score.
;
; @details 65 belongs between 70 and 60.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Scores]                                       ; load address of the list
  mov       edx, COUNT                                          ; load the count
  call      Show_List                                           ; show it
  lea       rcx, [Scores]                                       ; load address of the list
  mov       edx, 65                                             ; load the new score
  call      Insert                                              ; put it in
  lea       rcx, [Scores]                                       ; load address of the list
  mov       edx, COUNT                                          ; load the count
  call      Show_List                                           ; show it again
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
