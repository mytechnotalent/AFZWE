;
; FILE: waves.asm
;
; DESCRIPTION:
; Solution: when all enemies are dead, new ones come.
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
extern Count_Enemies                                            ; counts the living enemies
extern Draw_Level_Now                                           ; draws the whole level
extern GetRandomValue                                           ; gives a number by chance
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Noise                                                    ; says if a shot was heard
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
  db        "Waves", 0                                          ; title of the window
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
Wave_Place:
  resd      2                                                   ; X and Y of a new enemy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays our map.
;
; @details Each wave has one enemy more than the last one.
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
  mov       r12d, 2                                             ; the first wave has three
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
  call      Count_Enemies                                       ; how many are left?
  test      eax, eax                                            ; is it none?
  jnz       .main_Draw                                          ; branch if there are some
  inc       r12d                                                ; the next wave is larger
  mov       ebx, r12d                                           ; load its size
.main_Enemy:
  mov       ecx, 620                                            ; smallest X in the hall
  mov       edx, 1100                                           ; largest X
  call      GetRandomValue                                      ; ask for one
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [Wave_Place], xmm0                                  ; X of the enemy
  mov       ecx, 100                                            ; smallest Y of the hall
  mov       edx, 440                                            ; largest Y
  call      GetRandomValue                                      ; ask for one
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [Wave_Place+4], xmm0                                ; Y of the enemy
  mov       ecx, 3001                                           ; load the number of the imp
  lea       rdx, [Wave_Place]                                   ; load the place
  call      Add_Thing                                           ; put it there
  dec       ebx                                                 ; one less to do
  jnz       .main_Enemy                                         ; repeat for the whole wave
  mov       dword [Noise], 1                                    ; and they come at once
.main_Draw:
  call      Draw_Level_Now                                      ; then one picture of it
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
