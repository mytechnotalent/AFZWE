;
; FILE: move.asm
;
; DESCRIPTION:
; Solution: all enemies take a step.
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
Enemies:
  dd        4, 7, 50, 2                                         ; enemy 0: x, y, health, speed
  dd        9, 3, 20, 1                                         ; enemy 1
  dd        1, 5, 80, 3                                         ; enemy 2
Enemies_End:
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for one enemy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds the speed of each enemy to its column.
;
; @details rax goes from one enemy to the next.
;
; @param   None
; @retval  None
;
Move_Enemies:
.Move_Enemies_Start:
  lea       rax, [Enemies]                                      ; load address of the first enemy
  lea       r11, [Enemies_End]                                  ; load address behind the last one
.Move_Enemies_Next:
  mov       r10d, [rax+Enemy.speed]                             ; load the speed
  add       [rax+Enemy.x], r10d                                 ; move the enemy
  add       rax, Enemy_size                                     ; go to the next enemy
  cmp       rax, r11                                            ; compare both addresses
  jb        .Move_Enemies_Next                                  ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Shows all enemies.
;
; @details rbx goes from one enemy to the next. Its size is the step.
;
; @param   None
; @retval  None
;
Show_Enemies:
.Show_Enemies_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Enemies]                                      ; load address of the first enemy
.Show_Enemies_Next:
  mov       edx, [rbx+Enemy.x]                                  ; load the column
  mov       r8d, [rbx+Enemy.y]                                  ; load the row
  mov       r9d, [rbx+Enemy.health]                             ; load the health
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show one enemy
  add       rbx, Enemy_size                                     ; go to the next enemy
  lea       rax, [Enemies_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .Show_Enemies_Next                                  ; repeat for all
.Show_Enemies_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves all enemies and shows them.
;
; @details Each one has its own speed.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Move_Enemies                                        ; one step for all
  call      Show_Enemies                                        ; show them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
