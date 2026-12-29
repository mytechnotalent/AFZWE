;
; FILE: cells.asm
;
; DESCRIPTION:
; Solution: finds the cell of the grid for some places.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Places:
  dd        100, 60                                             ; X and Y of the first place
  dd        130, 60                                             ; the second one
  dd        900, 700                                            ; the third one
  dd        2047, 2047                                          ; the last one
Places_End:
Form:
  db        "column %2d  row %2d  cell %3d", 10, 0              ; one line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates cells of 128 units, 16 in each row.
;
; @details shr by 7 is the same as a division by 128.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Places]                                       ; begin with the first place
.main_Next:
  mov       edx, [rbx]                                          ; load X
  shr       edx, 7                                              ; which column is it?
  mov       r8d, [rbx+4]                                        ; load Y
  shr       r8d, 7                                              ; which row is it?
  mov       r9d, r8d                                            ; copy the row
  shl       r9d, 4                                              ; 16 cells in each row
  add       r9d, edx                                            ; and the column
  lea       rcx, [Form]                                         ; load address of the line
  call      printf                                              ; write it
  add       rbx, 8                                              ; go to the next place
  lea       rax, [Places_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
