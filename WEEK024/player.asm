;
; FILE: player.asm
;
; DESCRIPTION:
; Solution: moves a player with a place and a speed in memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Place_X:
  dd        64                                                  ; place to the side
Place_Y:
  dd        32                                                  ; place up and down
Speed_X:
  dd        8                                                   ; to the right
Speed_Y:
  dd        -4                                                  ; down

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a player for two pictures.
;
; @details The place has two numbers, and so has the speed.
;
; @param   None
; @retval  eax  both numbers of the place added, 104
;
main:
.main_Load:
  mov       ecx, [Speed_X]                                      ; load the speed to the side
  mov       edx, [Speed_Y]                                      ; load the speed up and down
.main_Move:
  add       [Place_X], ecx                                      ; first picture, to the side
  add       [Place_Y], edx                                      ; first picture, up and down
  add       [Place_X], ecx                                      ; second picture, to the side
  add       [Place_Y], edx                                      ; second picture, up and down
.main_Add:
  mov       eax, [Place_X]                                      ; load the first number
  add       eax, [Place_Y]                                      ; add the second number
  ret                                                           ; return to Windows
