;
; FILE: offsets.asm
;
; DESCRIPTION:
; Names for the parts of a struct.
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
Robot:
  dd        4, 7, 50, 2                                         ; column, row, health, speed
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for the robot
Text_Size:
  db        "size %d", 10, 0                                    ; line for the size

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads three parts of one enemy.
;
; @details rbx is the address of the enemy.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Robot]                                        ; load address of the enemy
  mov       edx, [rbx+Enemy.x]                                  ; load the column
  mov       r8d, [rbx+Enemy.y]                                  ; load the row
  mov       r9d, [rbx+Enemy.health]                             ; load the health
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Text_Size]                                    ; load address of the line
  mov       edx, Enemy_size                                     ; load the size of one enemy
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
