;
; FILE: box.asm
;
; DESCRIPTION:
; Solution: a function that will draw a box one day.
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
Text:
  db        "box at %d, %d with %d x %d points", 10, 0          ; line for one box

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Describes a box. Later it will draw one.
;
; @details It only hands its four numbers on, one place to the right.
;
; @param   ecx  place from the left
; @param   edx  place from the top
; @param   r8d  width
; @param   r9d  height
; @retval  None
;
Draw_Box:
.Draw_Box_Push_Registers:
  sub       rsp, 40                                             ; 32 bytes and the fifth place
.Draw_Box_Show:
  mov       [rsp+32], r9d                                       ; the height becomes place 5
  mov       r9d, r8d                                            ; the width becomes place 4
  mov       r8d, edx                                            ; the top becomes place 3
  mov       edx, ecx                                            ; the left becomes place 2
  lea       rcx, [Text]                                         ; the line becomes place 1
  call      printf                                              ; show it
.Draw_Box_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws a player and a wall.
;
; @details Both use the same function.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 100                                            ; the player, from the left
  mov       edx, 50                                             ; from the top
  mov       r8d, 16                                             ; width
  mov       r9d, 24                                             ; height
  call      Draw_Box                                            ; draw the player
  mov       ecx, 0                                              ; the wall, from the left
  mov       edx, 74                                             ; from the top
  mov       r8d, 320                                            ; width
  mov       r9d, 8                                              ; height
  call      Draw_Box                                            ; draw the wall
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
