;
; FILE: compass.asm
;
; DESCRIPTION:
; Solution: shows the direction in words and degrees.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Walls                                               ; draws all walls of the map
extern DrawText                                                 ; draws text
extern Drop_Body                                                ; puts a body on the floor at once
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern sprintf                                                  ; writes text into memory
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Turn_Player                                              ; turns the player
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Compass", 0                                        ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
East:
  db        "EAST  %d", 0                                       ; around 0 degrees
North:
  db        "NORTH  %d", 0                                      ; around 90 degrees
West:
  db        "WEST  %d", 0                                       ; around 180 degrees
South:
  db        "SOUTH  %d", 0                                      ; around 270 degrees
  align     8                                                   ; begin at a multiple of 8
Words:
  dq        East, North, West, South                            ; address of each word

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Written:
  resb      48                                                  ; room for the finished line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map.
;
; @details The angle becomes one of four words.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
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
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  call      Load_Light                                          ; build the shader
  call      Place_Player                                        ; go to the start
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player go?
  movss     xmm0, [Player+Body.x]                               ; load X
  addss     xmm0, [Move_X]                                      ; go this way
  movss     [Player+Body.x], xmm0                               ; store it
  movss     xmm0, [Player+Body.y]                               ; load Y
  addss     xmm0, [Move_Y]                                      ; go this way
  movss     [Player+Body.y], xmm0                               ; store it
  call      Set_Eye                                             ; the eye follows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
  cvttss2si eax, [Player+Body.angle]                            ; only whole degrees
  cdq                                                           ; idiv needs the sign in edx
  mov       r10d, 360                                           ; load one full turn
  idiv      r10d                                                ; the rest is less than one turn
  lea       r8d, [rdx+360]                                      ; it may be below 0
  test      edx, edx                                            ; is it?
  cmovns    r8d, edx                                            ; if not, take it as it is
  lea       eax, [r8+45]                                        ; half a quarter more
  xor       r11d, r11d                                          ; begin with the east
.main_Quarter:
  sub       eax, 90                                             ; take a quarter away
  js        .main_Word                                          ; branch if there was none left
  inc       r11d                                                ; go to the next word
  jmp       .main_Quarter                                       ; repeat
.main_Word:
  and       r11d, 3                                             ; after the south comes the east
  lea       r10, [Words]                                        ; load address of the table
  mov       rdx, [r10+r11*8]                                    ; load the word
  lea       rcx, [Written]                                      ; load address of the room
  call      sprintf                                             ; write the line into memory
  lea       rcx, [Written]                                      ; load address of the text
  mov       edx, 260                                            ; load X
  mov       r8d, 16                                             ; load Y
  mov       r9d, 20                                             ; load the size
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawText                                            ; draw the text
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
