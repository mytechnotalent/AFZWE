;
; FILE: beeps.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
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
; @brief   Pretends to make a sound.
;
; @details It uses r10 for its own work.
;
; @param   None
; @retval  None
;
Beep:
.Beep_Work:
  mov       r10d, 5                                             ; prepare the sound
.Beep_Next:
  dec       r10d                                                ; play a piece of it
  jnz       .Beep_Next                                          ; repeat until it is over
  ret                                                           ; return to caller

;
; @brief   Should beep three times and give 3.
;
; @details It never ends.
;
; @param   None
; @retval  eax  should be 3
;
main:
.main_Start:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10d, 0                                             ; no beep yet
.main_Next:
  call      Beep                                                ; make a sound
  inc       r10d                                                ; count it
  cmp       r10d, 3                                             ; compare with the count
  jl        .main_Next                                          ; repeat until all are done
  mov       eax, r10d                                           ; load the count
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
