;
; FILE: pieces.asm
;
; DESCRIPTION:
; Shows the pieces of the map, each in its own color.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Find_Leaf                                                ; finds the piece at a place
extern Load_Map                                                 ; loads all lists of a map
extern Make_Floors                                              ; cuts the whole map into pieces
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
  db        "Pieces", 0                                         ; title of the window
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Units:
  dd        2.8                                                 ; units of the map for one pixel
Left_Units:
  dd        -110.0                                              ; the window begins here, X
Top_Units:
  dd        1080.0                                              ; the window begins here, Y

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for each box of the window in which piece it is.
;
; @details The number of the piece is mixed into a color.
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
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  call      Make_Floors                                         ; cut the floors
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       r12d, r12d                                          ; begin at the top
.main_Row:
  xor       ebx, ebx                                            ; begin at the left edge
.main_Box:
  cvtsi2ss  xmm0, ebx                                           ; load X of the box
  mulss     xmm0, [Units]                                       ; as units of the map
  addss     xmm0, [Left_Units]                                  ; from the left edge
  cvtsi2ss  xmm2, r12d                                          ; load Y of the box
  mulss     xmm2, [Units]                                       ; as units of the map
  movss     xmm1, [Top_Units]                                   ; load the upper edge
  subss     xmm1, xmm2                                          ; the map counts up
  call      Find_Leaf                                           ; which piece is there?
  imul      eax, eax, 0x3D4C5B                                  ; mix the number into a color
  and       eax, 0x00FFFFFF                                     ; only red, green and blue
  or        eax, 0xFF303030                                     ; not clear and not too dark
  mov       [rsp+32], eax                                       ; the color is place 5
  mov       ecx, ebx                                            ; load X
  mov       edx, r12d                                           ; load Y
  mov       r8d, 4                                              ; load the width
  mov       r9d, 4                                              ; load the height
  call      DrawRectangle                                       ; draw the box
  add       ebx, 4                                              ; go to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Box                                           ; repeat for the whole row
  add       r12d, 4                                             ; go to the next row
  cmp       r12d, HEIGHT                                        ; compare with the bottom edge
  jb        .main_Row                                           ; repeat for all rows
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
