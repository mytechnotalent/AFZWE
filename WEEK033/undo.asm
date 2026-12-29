;
; FILE: undo.asm
;
; DESCRIPTION:
; Solution: takes back the last two moves.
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
; @brief   Remembers every place before the player moves.
;
; @details The last place is needed first, so a stack fits.
;
; @param   None
; @retval  eax  the place
;
main:
.main_Start:
  mov       eax, 10                                             ; the player stands at 10
.main_Move:
  push      rax                                                 ; remember the place
  add       eax, 5                                              ; first move
  push      rax                                                 ; remember the place
  add       eax, 20                                             ; second move
  push      rax                                                 ; remember the place
  sub       eax, 3                                              ; third move
.main_Undo:
  pop       rax                                                 ; take back the third move
  pop       rax                                                 ; take back the second move
.main_Clean:
  add       rsp, 8                                              ; forget the place that is left
  ret                                                           ; return to Windows
