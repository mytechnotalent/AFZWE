;
; FILE: time.asm
;
; DESCRIPTION:
; Solution: shows how long the level takes.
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
extern Draw_Number                                              ; draws a number, digit by digit
extern Level_Done                                               ; says if the level is finished
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step                                                     ; seconds since the last picture
extern Step_Level                                               ; runs the whole level

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Time", 0                                           ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Seconds:
  resd      1                                                   ; seconds since the start

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays our map.
;
; @details The clock stops at the exit.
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
  cmp       dword [Level_Done], 0                               ; is the level finished?
  jne       .main_Draw                                          ; branch if it is
  movss     xmm0, [Seconds]                                     ; load the seconds so far
  addss     xmm0, [Step]                                        ; add the time of this picture
  movss     [Seconds], xmm0                                     ; store them
.main_Draw:
  call      Draw_Level_Now                                      ; then one picture of it
  cvttss2si ecx, [Seconds]                                      ; only whole seconds
  mov       edx, 310                                            ; load X of the right edge
  mov       r8d, 6                                              ; load Y
  call      Draw_Number                                         ; draw them
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
