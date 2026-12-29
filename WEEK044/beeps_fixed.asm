;
; FILE: beeps_fixed.asm
;
; DESCRIPTION:
; Solution: the repaired program.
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
; @brief   Beeps three times and gives 3.
;
; @details Beep must not change ebx.
;
; @param   None
; @retval  eax  the number 3
;
main:
.main_Start:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 0                                              ; no beep yet
.main_Next:
  call      Beep                                                ; make a sound
  inc       ebx                                                 ; count it
  cmp       ebx, 3                                              ; compare with the count
  jl        .main_Next                                          ; repeat until all are done
  mov       eax, ebx                                            ; load the count
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
