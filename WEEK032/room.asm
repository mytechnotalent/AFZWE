;
; FILE: room.asm
;
; DESCRIPTION:
; Draws a room from above.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 12                            ; places in one row
HEIGHT                        equ 5                             ; number of rows
NEW_LINE                      equ 10                            ; code for a new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws walls at the edge and a floor inside.
;
; @details ebx is the row, r12d is the column. One loop runs inside the other.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, 0                                              ; begin with the first row
.main_Row:
  mov       r12d, 0                                             ; begin with the first column
.main_Column:
  mov       ecx, '#'                                            ; expect a wall
  cmp       ebx, 0                                              ; first row?
  je        .main_Draw                                          ; yes, wall
  cmp       ebx, HEIGHT-1                                       ; last row?
  je        .main_Draw                                          ; yes, wall
  cmp       r12d, 0                                             ; first column?
  je        .main_Draw                                          ; yes, wall
  cmp       r12d, WIDTH-1                                       ; last column?
  je        .main_Draw                                          ; yes, wall
  mov       ecx, '.'                                            ; it is floor
.main_Draw:
  call      putchar                                             ; draw one place
  inc       r12d                                                ; go to the next column
  cmp       r12d, WIDTH                                         ; compare with the width
  jl        .main_Column                                        ; repeat for the whole row
.main_Row_Done:
  mov       ecx, NEW_LINE                                       ; load the code for a new line
  call      putchar                                             ; end the row
  inc       ebx                                                 ; go to the next row
  cmp       ebx, HEIGHT                                         ; compare with the height
  jl        .main_Row                                           ; repeat for all rows
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
