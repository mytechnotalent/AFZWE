;
; FILE: poster.asm
;
; DESCRIPTION:
; Solution: our own picture on all walls of the hall.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Canvas                                                   ; here a picture is painted
extern Clear_Canvas                                             ; prepares the canvas for a picture
extern Close_Screen                                             ; closes the window
extern Draw_Walls                                               ; draws all walls of the map
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern Get_Wall                                                 ; gets a picture for walls
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Pictures                                                 ; table with all pictures
extern rlLoadTexture                                            ; sends a picture to the card
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Stop_View                                                ; goes back to flat drawing
extern To_Front                                                 ; arrow in front of the eye

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Poster", 0                                         ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        600.0, 60.0, 56.0                                   ; X, Y and height
  dd        35.0                                                ; degrees where it looks
Turn_Speed:
  dd        90.0                                                ; degrees in one second
Fly_Speed:
  dd        200.0                                               ; units in one second
  align     8                                                   ; begin at a multiple of 8
Old_Name:
  dq        "OCONCI30"                                          ; name of the wall picture

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a picture that a program has painted.
;
; @details It takes the place of a picture that is on the card already.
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
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  call      Load_Colors                                         ; load the colors
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
  call      Load_Pictures                                       ; load the pictures
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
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
  lea       rcx, [Canvas]                                       ; load address of the points
  mov       edx, 128                                            ; load the width
  mov       r8d, 128                                            ; load the height
  mov       r9d, 7                                              ; four bytes for each point
  mov       dword [rsp+32], 1                                   ; only this size
  call      rlLoadTexture                                       ; send it to the card
  mov       ebx, eax                                            ; keep the number of the card
  mov       rcx, [Old_Name]                                     ; load the name of the wall picture
  call      Get_Wall                                            ; which number does it have?
  shl       eax, 5                                              ; 32 bytes for each picture
  lea       r10, [Pictures]                                     ; load address of the table
  mov       [r10+rax+Picture.card], ebx                         ; from now on it is our picture
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       ecx, KEY_LEFT                                       ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Right:
  mov       ecx, KEY_RIGHT                                      ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Fly                                           ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Fly:
  mov       ecx, KEY_UP                                         ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_World                                         ; branch if it is
  movss     xmm2, [Fly_Speed]                                   ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  movss     xmm0, [To_Front]                                    ; X of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye]                                         ; add the old place
  movss     [Eye], xmm0                                         ; store it
  movss     xmm0, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye+4]                                       ; add the old place
  movss     [Eye+4], xmm0                                       ; store it
.main_World:
  call      Set_View                                            ; make the three arrows
  call      Start_View                                          ; now corners are places on the map
  call      Draw_Walls                                          ; draw all walls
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
