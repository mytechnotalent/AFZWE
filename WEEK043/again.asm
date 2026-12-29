;
; FILE: again.asm
;
; DESCRIPTION:
; The guessing game asks if the player wants another game.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

HIGHEST                       equ 100                           ; largest secret number
TRIES                         equ 7                             ; how many guesses the player has

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Seed:
  dd        1                                                   ; where the row of numbers begins
Text_Start:
  db        "I think of a number from 1 to %d.", 10             ; first line
  db        "You have %d tries.", 10, 0                         ; second line
Text_Ask:
  db        "Guess %d: ", 0                                     ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Low:
  db        "Too low.", 10, 0                                   ; line for a small number
Text_High:
  db        "Too high.", 10, 0                                  ; line for a large number
Text_Again:
  db        "Another game? (y or n)", 10, 0                     ; question after a game
Text_Won:
  db        "Right! Tries: %d", 10, 0                           ; line for the winner
Text_Lost:
  db        "It was %d. Next time!", 10, 0                      ; line for the loser

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Guess:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a number that looks like chance.
;
; @details The next number is calculated from the last one.
;
; @param   ecx  how many different numbers
; @retval  eax  a number from 0 to that count minus 1
;
Random:
.Random_Next:
  mov       ecx, ecx                                            ; keep the count
  imul      eax, [Seed], 1103515245                             ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       [Seed], eax                                         ; keep it for the next time
.Random_Cut:
  shr       eax, 16                                             ; the upper bits are better mixed
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; edx is the remainder
  mov       eax, edx                                            ; give it back
  ret                                                           ; return to caller

;
; @brief   Asks until the player types a number.
;
; @details What scanf did not understand is thrown away, up to the Enter key.
;
; @param   ecx  number of the try
; @retval  eax  1 for a guess, 0 if there is no more input
;
Read_Guess:
.Read_Guess_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number of the try
.Read_Guess_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  mov       edx, ebx                                            ; load the number of the try
  call      printf                                              ; show it
  lea       rcx, [Format]                                       ; load address of the format
  lea       rdx, [Guess]                                        ; load address of the guess
  call      scanf                                               ; wait for the guess
  cmp       eax, 1                                              ; was one number understood?
  je        .Read_Guess_Pop_Registers                           ; yes, return 1
.Read_Guess_Clean:
  call      getchar                                             ; take one letter away
  cmp       eax, 10                                             ; was it the Enter key?
  je        .Read_Guess_Ask                                     ; yes, ask again
  cmp       eax, -1                                             ; is there no more input?
  jne       .Read_Guess_Clean                                   ; there is, take the next one away
  mov       eax, 0                                              ; nobody will answer any more
.Read_Guess_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Plays until the player has enough.
;
; @details ebx is the secret number, r12d is the number of the try.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
.main_Prepare:
  mov       dword [Seed], 1                                     ; always the same row, to test
.main_Game:
  mov       ecx, HIGHEST                                        ; load the count of numbers
  call      Random                                              ; choose one
  lea       ebx, [rax+1]                                        ; from 1 to 100
  mov       r12d, 1                                             ; the first try
  lea       rcx, [Text_Start]                                   ; load address of the line
  mov       edx, HIGHEST                                        ; load the largest number
  mov       r8d, TRIES                                          ; load the number of tries
  call      printf                                              ; show it
.main_Next:
  mov       ecx, r12d                                           ; load the number of the try
  call      Read_Guess                                          ; ask the player
  cmp       eax, 0                                              ; is there no more input?
  je        .main_Lost                                          ; then the game is over
.main_Compare:
  lea       rcx, [Text_Low]                                     ; expect that it is too low
  cmp       [Guess], ebx                                        ; compare with the secret number
  je        .main_Won                                           ; branch if both are equal
  jl        .main_Hint                                          ; branch if it is less
  lea       rcx, [Text_High]                                    ; it is too high
.main_Hint:
  call      printf                                              ; show the hint
  inc       r12d                                                ; go to the next try
  cmp       r12d, TRIES                                         ; compare with the last one
  jle       .main_Next                                          ; repeat until all are used
.main_Lost:
  lea       rcx, [Text_Lost]                                    ; load address of the sad line
  mov       edx, ebx                                            ; load the secret number
  jmp       .main_Show                                          ; skip the other part
.main_Won:
  lea       rcx, [Text_Won]                                     ; load address of the good line
  mov       edx, r12d                                           ; load the number of tries
.main_Show:
  call      printf                                              ; show the last line
.main_Ask:
  lea       rcx, [Text_Again]                                   ; load address of the question
  call      printf                                              ; show it
.main_Letter:
  call      getchar                                             ; read one letter
  cmp       eax, 'y'                                            ; is it yes?
  je        .main_Game                                          ; yes, begin a new game
  cmp       eax, 'n'                                            ; is it no?
  je        .main_Pop_Registers                                 ; yes, the end
  cmp       eax, -1                                             ; is there no more input?
  jne       .main_Letter                                        ; there is, read the next letter
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
