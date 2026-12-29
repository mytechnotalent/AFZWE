;
; FILE: board.asm
;
; DESCRIPTION:
; Solution: each number key plays one sound.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DrawText                                                 ; draws text
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Load_Sounds                                              ; loads all sounds
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Sounds_Wanted                                            ; sounds that somebody asked for
extern Step_Sounds                                              ; plays what was asked for

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Sound board", 0                                    ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
Text:
  db        "PRESS 1 TO 9", 0                                   ; what to do

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays the sounds of the game.
;
; @details The keys 1 to 9 stand for the sounds 0 to 8.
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
  call      Add_Wad                                             ; load it
  call      Load_Sounds                                         ; load the sounds
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       ebx, 8                                              ; begin with the last sound
.main_Key:
  lea       ecx, [rbx+'1']                                      ; load the key for this sound
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Skip                                          ; branch if it is
  bts       [Sounds_Wanted], ebx                                ; ask for the sound
.main_Skip:
  dec       ebx                                                 ; go to the sound before
  jns       .main_Key                                           ; repeat for all
  call      Step_Sounds                                         ; play what was asked for
  lea       rcx, [Text]                                         ; load address of the text
  mov       edx, 230                                            ; load X
  mov       r8d, 185                                            ; load Y
  mov       r9d, 24                                             ; load the size
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawText                                            ; draw the text
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
