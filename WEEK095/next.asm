;
; FILE: next.asm
;
; DESCRIPTION:
; Solution: after MAP01 comes MAP02, and so on.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Level_Now                                           ; draws the whole level
extern Level_Done                                               ; says if the level is finished
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step_Level                                               ; runs the whole level

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Next map", 0                                       ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays our map.
;
; @details If there is no next map, the first one begins again.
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
  call      Load_Light                                          ; build the shader
  call      Load_Weapons                                        ; load the weapons
  call      Load_Screen                                         ; load numbers and letters
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; load the map
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
  call      Draw_Level_Now                                      ; then one picture of it
  cmp       dword [Level_Done], 0                               ; is the level finished?
  je        .main_Next_Not                                      ; branch if not
  inc       byte [Name_Of_Map+4]                                ; the last digit goes up by 1
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; try this map
  test      eax, eax                                            ; did it work?
  jnz       .main_Next_Not                                      ; branch if it did
  mov       byte [Name_Of_Map+4], '1'                           ; back to the first one
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; begin again
.main_Next_Not:
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
