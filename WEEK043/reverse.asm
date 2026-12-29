;
; FILE: reverse.asm
;
; DESCRIPTION:
; Solution: now the computer guesses.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Start:
  db        "Think of a number from 1 to 100.", 10              ; first line
  db        "Answer with l (too low), h (too high)"             ; second line
  db        " or r (right).", 10, 0                             ; and its end
Text_Ask:
  db        "Is it %d? ", 0                                     ; question
Text_Won:
  db        "Found! Questions: %d", 10, 0                       ; last line
Text_Cheat:
  db        "That is not possible!", 10, 0                      ; line for a wrong answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Always asks for the number in the middle.
;
; @details r12d and r13d are the ends, ebx is the middle, r14d counts.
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
  mov       r12d, 1                                             ; lowest number that is possible
  mov       r13d, 100                                           ; highest number that is possible
  mov       r14d, 0                                             ; no question yet
  lea       rcx, [Text_Start]                                   ; load address of the line
  call      printf                                              ; show it
.main_Next:
  cmp       r12d, r13d                                          ; is any number left?
  jg        .main_Cheat                                         ; no, an answer was wrong
  lea       ebx, [r12+r13]                                      ; add both ends
  shr       ebx, 1                                              ; the half is the middle
  inc       r14d                                                ; count the question
  lea       rcx, [Text_Ask]                                     ; load address of the line
  mov       edx, ebx                                            ; load the middle
  call      printf                                              ; show it
.main_Read:
  call      getchar                                             ; read one letter
  cmp       eax, 'r'                                            ; right?
  je        .main_Won                                           ; branch if it is
  cmp       eax, 'l'                                            ; too low?
  je        .main_Low                                           ; branch if it is
  cmp       eax, 'h'                                            ; too high?
  je        .main_High                                          ; branch if it is
  cmp       eax, -1                                             ; is there no more input?
  jne       .main_Read                                          ; ignore everything else
  jmp       .main_Done                                          ; nobody will answer any more
.main_Low:
  lea       r12d, [rbx+1]                                       ; it lies above the middle
  jmp       .main_Next                                          ; ask again
.main_High:
  lea       r13d, [rbx-1]                                       ; it lies below the middle
  jmp       .main_Next                                          ; ask again
.main_Cheat:
  lea       rcx, [Text_Cheat]                                   ; load address of the line
  call      printf                                              ; show it
  jmp       .main_Done                                          ; skip the last part
.main_Won:
  lea       rcx, [Text_Won]                                     ; load address of the line
  mov       edx, r14d                                           ; load the count
  call      printf                                              ; show it
.main_Done:
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
