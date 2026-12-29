;
; FILE: screen.asm
;
; DESCRIPTION:
; Solution: keeps the player on the screen.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves the player and stops at both sides.
;
; @details The screen has the places 0 to 99.
;
; @param   None
; @retval  eax  the new place
;
main:
.main_Start:
  mov       eax, 95                                             ; load the place
  add       eax, 8                                              ; add the speed
.main_Left:
  cmp       eax, 0                                              ; compare with the left side
  jge       .main_Right                                         ; branch if it is not too small
  mov       eax, 0                                              ; stop at the left side
.main_Right:
  cmp       eax, 99                                             ; compare with the right side
  jle       .main_Done                                          ; branch if it is not too large
  mov       eax, 99                                             ; stop at the right side
.main_Done:
  ret                                                           ; return to Windows
