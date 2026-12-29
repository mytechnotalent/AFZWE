;
; FILE: bounce.asm
;
; DESCRIPTION:
; Solution: a ball that turns around at a wall.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

START                         equ 100                           ; place at the start
SPEED                         equ -8                            ; to the left

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a ball to the left, and then back.
;
; @details The same add works for both directions.
;
; @param   None
; @retval  eax  the new place, 92
;
main:
.main_Left:
  mov       eax, START                                          ; load the place
  mov       ecx, SPEED                                          ; load the speed
  add       eax, ecx                                            ; first picture
  add       eax, ecx                                            ; second picture
  add       eax, ecx                                            ; third picture
.main_Right:
  neg       ecx                                                 ; the ball hits the wall
  add       eax, ecx                                            ; fourth picture
  add       eax, ecx                                            ; fifth picture
  ret                                                           ; return to Windows
