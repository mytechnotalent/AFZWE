;
; FILE: fixed.asm
;
; DESCRIPTION:
; Solution: rows of a picture count from the top to the bottom.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Corners                                                  ; corners of the shape to draw
extern Draw_Shape                                               ; draws the shape in Corners
extern Eye                                                      ; where the player looks from
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
extern memcpy                                                   ; copies bytes
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Stop_View                                                ; goes back to flat drawing

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "One wall", 0                                       ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "OSWTCHE6"                                          ; name of the picture
My_Wall:
  dd        -100.0, 150.0, 0.0, 0.0, 1.0                        ; corner 0, at the bottom left
  dd        -100.0, 150.0, 128.0, 0.0, 0.0                      ; corner 1, at the top left
  dd        150.0, 150.0, 128.0, 1.0, 0.0                       ; corner 2, at the top right
  dd        150.0, 150.0, 0.0, 1.0, 1.0                         ; corner 3, at the bottom right
Start_Eye:
  dd        0.0, 0.0, 64.0                                      ; X, Y and height
  dd        70.0                                                ; degrees where it looks

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a single wall.
;
; @details Each corner knows its place on the map and in the picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rcx, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; get it
  mov       ebx, eax                                            ; keep its number
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
  call      Set_View                                            ; make the three arrows
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Start_View                                          ; now corners are places on the map
  lea       rcx, [Corners]                                      ; load address of the shape
  lea       rdx, [My_Wall]                                      ; load address of our wall
  mov       r8d, 4*Corner_size                                  ; load the number of bytes
  call      memcpy                                              ; copy all four corners
  mov       ecx, ebx                                            ; load the number of the picture
  mov       edx, 4                                              ; four corners
  mov       r8d, 255                                            ; full light
  call      Draw_Shape                                          ; draw the wall
  call      Stop_View                                           ; now corners are pixels again
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
