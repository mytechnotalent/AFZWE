;
; FILE: broken.asm
;
; DESCRIPTION:
; A program with a mistake: the picture falls into pieces.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Canvas                                                   ; here a picture is painted
extern Canvas_Height                                            ; height of the canvas in points
extern Canvas_Width                                             ; width of the canvas in points
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Get_Sprite                                               ; gets a picture of a thing
extern Load_Colors                                              ; loads the 256 colors of the game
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
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "SARGA1"                                            ; its name

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws every point of the canvas as a box.
;
; @details The number of a point is split into row and column.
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
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rcx, [Wanted]                                       ; load the name of the picture
  call      Get_Sprite                                          ; paint it on the canvas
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
  div       dword [Canvas_Height]                               ; row in eax, column in edx
  mov       r10d, edx                                           ; keep the column
  imul      edx, eax, 6                                         ; Y of the box
  imul      ecx, r10d, 6                                        ; X of the box
  mov       r8d, 6                                              ; load the width
  mov       r9d, 6                                              ; load the height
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
