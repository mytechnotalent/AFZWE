;
; FILE: stairs.asm
;
; DESCRIPTION:
; Solution: draws stairs.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

HEIGHT                        equ 5                             ; number of steps

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws one more letter in each row.
;
; @details The row number is the end of the inner loop.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, 1                                              ; begin with row 1
.main_Row:
  mov       r12d, 0                                             ; nothing is drawn yet
.main_Column:
  mov       ecx, '#'                                            ; load the letter
  call      putchar                                             ; draw it
  inc       r12d                                                ; count it
  cmp       r12d, ebx                                           ; compare with the row number
  jl        .main_Column                                        ; repeat until they are equal
.main_Row_Done:
  mov       ecx, 10                                             ; load the code for a new line
  call      putchar                                             ; end the row
  inc       ebx                                                 ; go to the next row
  cmp       ebx, HEIGHT                                         ; compare with the last row
  jle       .main_Row                                           ; repeat for all rows
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
