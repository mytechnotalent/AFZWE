;
; FILE: team.asm
;
; DESCRIPTION:
; Solution: a team of three, and one gets medicine.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Enemy                                                     ; one enemy
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
.health:
  resd      1                                                   ; points until it is defeated
.speed:
  resd      1                                                   ; places that it moves in one step
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Team:
  dd        4, 7, 50, 2                                         ; member 0: x, y, health, speed
  dd        9, 3, 20, 1                                         ; member 1
  dd        1, 5, 80, 3                                         ; member 2
Team_End:
Text:
  db        "health %d", 10, 0                                  ; line for one member

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Heals the weakest member of a team.
;
; @details First it finds the member, then it changes it.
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
  lea       rbx, [Team]                                         ; load address of the first member
  mov       r12, rbx                                            ; expect that it is the weakest
  lea       r13, [Team_End]                                     ; load address behind the last one
.main_Next:
  mov       eax, [rbx+Enemy.health]                             ; load the health
  cmp       eax, [r12+Enemy.health]                             ; compare with the weakest
  jge       .main_Skip                                          ; branch if it is not weaker
  mov       r12, rbx                                            ; keep its address
.main_Skip:
  add       rbx, Enemy_size                                     ; go to the next member
  cmp       rbx, r13                                            ; compare both addresses
  jb        .main_Next                                          ; repeat for all
.main_Heal:
  add       dword [r12+Enemy.health], 25                        ; give medicine
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [r12+Enemy.health]                             ; load the new health
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
