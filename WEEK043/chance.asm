;
; FILE: chance.asm
;
; DESCRIPTION:
; Solution: an enemy that hits 30 times out of 100.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

CHANCE                        equ 30                            ; hits out of 100 shots
SHOTS                         equ 1000                          ; number of shots

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Seed:
  dd        1                                                   ; where the row of numbers begins
Text:
  db        "%d of %d shots hit", 10, 0                         ; line for the result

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
; @brief   Shoots a thousand times and counts the hits.
;
; @details A shot hits if a number from 0 to 99 is less than 30.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, SHOTS                                          ; load the number of shots
  mov       r12d, 0                                             ; no hit yet
.main_Next:
  mov       ecx, 100                                            ; numbers from 0 to 99
  call      Random                                              ; ask for chance
  cmp       eax, CHANCE                                         ; compare with the limit
  jge       .main_Missed                                        ; branch if it is not less
  inc       r12d                                                ; count the hit
.main_Missed:
  dec       ebx                                                 ; one shot less
  jnz       .main_Next                                          ; repeat for all shots
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the hits
  mov       r8d, SHOTS                                          ; load the shots
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
