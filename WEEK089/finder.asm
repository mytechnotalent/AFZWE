;
; FILE: finder.asm
;
; DESCRIPTION:
; Solution: measures how far the next wall is.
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
extern Eye                                                      ; where the player looks from
extern Fall_Body                                                ; lets a body stand or fall
extern Follow_Ray                                               ; finds the first line that counts
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Ray                                                      ; a straight way: start and arrow
extern Ray_End                                                  ; which part of the way is free
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern sprintf                                                  ; writes text into memory
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Stops_Ray                                                ; asks if a line stops the ray
extern To_Front                                                 ; arrow in front of the eye
extern Turn_Player                                              ; turns the player
extern Use_Hand                                                 ; uses what is in front of us
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Range finder", 0                                   ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Far_Way:
  dd        4000.0                                              ; length of the ray
Form:
  db        "%d units", 0                                       ; line for the number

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
; @brief   Walks through the map and opens doors.
;
; @details The ray knows the part, the arrow the whole way.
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
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Move_X]                                      ; load the way, X
  movss     xmm1, [Move_Y]                                      ; load the way, Y
  call      Move_Body                                           ; go there, if there is room
  lea       rcx, [Player]                                       ; load the player
  call      Fall_Body                                           ; stand on the floor, or fall
  mov       ecx, 'E'                                            ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Doors                                         ; branch if it is
  call      Use_Hand                                            ; use what is in front
.main_Doors:
  call      Move_Doors                                          ; doors and lifts go on
  call      Set_Eye                                             ; the eye follows
  mov       rax, [Eye]                                          ; load X and Y at once
  mov       [Ray], rax                                          ; the ray begins at the eye
  mov       eax, [Eye+8]                                        ; load the height
  mov       [Ray+8], eax                                        ; the ray begins at the eye
  movss     xmm0, [To_Front]                                    ; load the arrow, X
  mulss     xmm0, [Far_Way]                                     ; make it long
  movss     [Ray+12], xmm0                                      ; way of the ray, X
  movss     xmm0, [To_Front+4]                                  ; load the arrow, Y
  mulss     xmm0, [Far_Way]                                     ; make it long
  movss     [Ray+16], xmm0                                      ; way of the ray, Y
  mov       dword [Ray+20], 0                                   ; it doesn't climb
  lea       rcx, [Stops_Ray]                                    ; walls and steps count
  call      Follow_Ray                                          ; what is in front of us?
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
  movss     xmm0, [Ray_End]                                     ; load the part of the way
  mulss     xmm0, [Far_Way]                                     ; times the whole way
  cvttss2si r8d, xmm0                                           ; only whole units
  lea       rcx, [Written]                                      ; load address of the room
  lea       rdx, [Form]                                         ; load address of the form
  call      sprintf                                             ; write the line into memory
  lea       rcx, [Written]                                      ; load address of the text
  mov       edx, 270                                            ; load X
  mov       r8d, 360                                            ; load Y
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
