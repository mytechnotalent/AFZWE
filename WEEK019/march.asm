;
; FILE: march.asm
;
; DESCRIPTION:
; Solution: moves a player to the right.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

START                         equ 100                           ; place at the start
SPEED                         equ 8                             ; points for each picture
WALL                          equ 5                             ; points that the wall pushes back

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a player for three pictures.
;
; @details At the end a wall pushes the player back.
;
; @param   None
; @retval  eax  the new place, 119
;
main:
.main_Start:
  mov       eax, START                                          ; load the place
  add       eax, SPEED                                          ; first picture
  add       eax, SPEED                                          ; second picture
  add       eax, SPEED                                          ; third picture
  sub       eax, WALL                                           ; the wall pushes back
  ret                                                           ; return to Windows
