;
; FILE: barrels.asm
;
; DESCRIPTION:
; Solution: a circle of barrels around the player.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Thing                                                ; puts a new thing on the map
extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Things                                              ; draws all things
extern Draw_Walls                                               ; draws all walls of the map
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Load_Things                                              ; puts all things in their places
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step_Things                                              ; runs all items and effects
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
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
  db        "Barrels", 0                                        ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Circle:
  dd        90.0                                                ; radius of the circle
Between:
  dd        30.0                                                ; degrees from barrel to barrel

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Around:
  resd      1                                                   ; angle of the next barrel
Barrel:
  resd      2                                                   ; X and Y of the next barrel

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map with all its things.
;
; @details Sine and cosine say where the barrels stand.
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
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  call      Load_Light                                          ; build the shader
  call      Load_Things                                         ; put things in place
  call      Place_Player                                        ; go to the start
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
  mov       ebx, 12                                             ; load the number of barrels
.main_Barrel:
  movss     xmm0, [Around]                                      ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Circle]                                      ; as long as the radius
  addss     xmm0, [Player+Body.x]                               ; from the player
  movss     [Barrel], xmm0                                      ; X of the barrel
  movss     xmm0, [Around]                                      ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Circle]                                      ; as long as the radius
  addss     xmm0, [Player+Body.y]                               ; from the player
  movss     [Barrel+4], xmm0                                    ; Y of the barrel
  mov       ecx, 2035                                           ; load the number of a barrel
  lea       rdx, [Barrel]                                       ; load the place
  call      Add_Thing                                           ; put it there
  movss     xmm0, [Around]                                      ; load the angle
  addss     xmm0, [Between]                                     ; go to the next one
  movss     [Around], xmm0                                      ; store it
  dec       ebx                                                 ; one less to do
  jnz       .main_Barrel                                        ; repeat for all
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
  call      Step_Things                                         ; items turn, lamps are solid
  call      Set_Eye                                             ; the eye follows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Draw_Things                                         ; draw all things
  call      Stop_Light                                          ; the usual shader draws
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
