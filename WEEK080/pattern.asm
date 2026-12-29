;
; FILE: pattern.asm
;
; DESCRIPTION:
; Solution: a picture that nobody has painted.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Canvas                                                   ; here a picture is painted
extern Canvas_Height                                            ; height of the canvas in points
extern Canvas_Width                                             ; width of the canvas in points
extern Clear_Canvas                                             ; prepares the canvas for a picture
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Canvas", 0                                         ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws every point of the canvas as a box.
;
; @details One instruction, xor, makes the whole pattern.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  mov       ecx, 128                                            ; load the width
  mov       edx, 128                                            ; load the height
  call      Clear_Canvas                                        ; prepare the canvas
  lea       r10, [Canvas]                                       ; load address of the canvas
  xor       r11d, r11d                                          ; begin with point 0
.main_Paint:
  mov       eax, r11d                                           ; copy the number of the point
  shr       eax, 7                                              ; its row
  xor       eax, r11d                                           ; row and column together
  and       eax, 127                                            ; a number from 0 to 127
  shl       eax, 9                                              ; it is green now, and twice as bright
  or        eax, 0xFF000000                                     ; it is not clear
  mov       [r10+r11*4], eax                                    ; paint the point
  inc       r11d                                                ; go to the next point
  cmp       r11d, 128*128                                       ; compare with the number of points
  jb        .main_Paint                                         ; repeat for all
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin with point 0
.main_Point:
  lea       r10, [Canvas]                                       ; load address of the canvas
  mov       eax, [r10+rbx*4]                                    ; load the color of the point
  mov       [rsp+32], eax                                       ; the color is place 5
  mov       eax, ebx                                            ; copy the number of the point
  xor       edx, edx                                            ; div needs edx
  div       dword [Canvas_Width]                                ; row in eax, column in edx
  mov       r10d, edx                                           ; keep the column
  imul      edx, eax, 3                                         ; Y of the box
  imul      ecx, r10d, 3                                        ; X of the box
  mov       r8d, 3                                              ; load the width
  mov       r9d, 3                                              ; load the height
  call      DrawRectangle                                       ; draw the point as a box
  inc       ebx                                                 ; go to the next point
  mov       eax, [Canvas_Width]                                 ; load the width
  imul      eax, [Canvas_Height]                                ; number of all points
  cmp       ebx, eax                                            ; compare with it
  jb        .main_Point                                         ; repeat for all
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
