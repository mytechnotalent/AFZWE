;
; FILE: healthbar.asm
;
; DESCRIPTION:
; Solution: a bar that shows the health.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 10                            ; places in the bar

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws full places first, then empty ones.
;
; @details One place stands for 10 points.
;
; @param   ecx  health from 0 to 100
; @retval  None
;
Show_Bar:
.Show_Bar_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, ecx                                            ; load the health
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 10                                             ; points for one place
  div       ecx                                                 ; eax is the number of full places
  mov       ebx, eax                                            ; keep it
  mov       r12d, 0                                             ; begin at the left
  mov       ecx, '['                                            ; load the letter
  call      putchar                                             ; begin the bar
.Show_Bar_Next:
  mov       ecx, '#'                                            ; expect a full place
  cmp       r12d, ebx                                           ; compare with the full places
  jl        .Show_Bar_Draw                                      ; branch if it is full
  mov       ecx, '-'                                            ; it is empty
.Show_Bar_Draw:
  call      putchar                                             ; draw one place
  inc       r12d                                                ; go to the next place
  cmp       r12d, WIDTH                                         ; compare with the width
  jl        .Show_Bar_Next                                      ; repeat for the whole bar
.Show_Bar_End:
  mov       ecx, ']'                                            ; load the letter
  call      putchar                                             ; end the bar
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Bar_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the health of three players.
;
; @details 65 fills six places, because the rest is thrown away.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 100                                            ; full health
  call      Show_Bar                                            ; draw it
  mov       ecx, 65                                             ; some health
  call      Show_Bar                                            ; draw it
  mov       ecx, 0                                              ; no health
  call      Show_Bar                                            ; draw it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
