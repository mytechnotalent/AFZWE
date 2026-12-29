;
; FILE: nearest.asm
;
; DESCRIPTION:
; Solution: which enemy is the nearest one?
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
  db        "enemy %d, %d steps", 10, 0                         ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the steps to every enemy and keeps the smallest count.
;
; @details Steps to the side and steps up or down are added.
;
; @param   ecx  column of the player
; @param   edx  row of the player
; @retval  eax  number of the enemy, r10d  the steps
;
Find_Nearest:
.Find_Nearest_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Enemies]                                      ; load address of the first enemy
  xor       r12d, r12d                                          ; begin with enemy 0
  mov       r10d, 1000000                                       ; nothing is near yet
  xor       eax, eax                                            ; expect enemy 0
.Find_Nearest_Next:
  mov       r11d, [rbx+Enemy.x]                                 ; load the column
  sub       r11d, ecx                                           ; how far to the side?
  mov       r13d, r11d                                          ; copy it
  neg       r13d                                                ; turn the sign around
  cmovns    r11d, r13d                                          ; take the one without a sign
  mov       r13d, [rbx+Enemy.y]                                 ; load the row
  sub       r13d, edx                                           ; how far up or down?
  jns       .Find_Nearest_Compare                               ; branch if it is not below 0
  neg       r13d                                                ; remove the sign
.Find_Nearest_Compare:
  add       r11d, r13d                                          ; add both ways
  cmp       r11d, r10d                                          ; compare with the best so far
  jge       .Find_Nearest_Skip                                  ; branch if it is not nearer
  mov       r10d, r11d                                          ; keep the steps
  mov       eax, r12d                                           ; keep the number
.Find_Nearest_Skip:
  add       rbx, Enemy_size                                     ; go to the next enemy
  inc       r12d                                                ; count
  cmp       r12d, 3                                             ; compare with the count
  jl        .Find_Nearest_Next                                  ; repeat for all
.Find_Nearest_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Searches the nearest enemy.
;
; @details The player stands in column 8 and row 5.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 8                                              ; load the column of the player
  mov       edx, 5                                              ; load the row of the player
  call      Find_Nearest                                        ; search
  mov       r8d, r10d                                           ; load the steps
  mov       edx, eax                                            ; load the number of the enemy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
