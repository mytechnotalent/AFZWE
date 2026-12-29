;
; FILE: fair.asm
;
; DESCRIPTION:
; Solution: compares health of the enemies with your bullets.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Load_Map                                                 ; loads all lists of a map
extern Place_List                                               ; all things that the map asks for
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../72-items/my_map.wad", 0                         ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Needed:
  dd        3004, 20, 9, 30, 3001, 60, 3002, 150                ; enemies and their health
Needed_End:
Given:
  dd        2007, 90, 2008, 224, 2001, 448                      ; what bullets and shells can do
Given_End:
Form_Needed:
  db        "the enemies have  %d", 10, 0                       ; health of all enemies
Form_Given:
  db        "you can do        %d", 10, 0                       ; damage of all bullets
Form_Fault:
  db        "This file has no MAP01.", 10, 0                    ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds the points of all things that are in a table.
;
; @details A table has pairs: type and points.
;
; @param   rcx  address of the table
; @param   rdx  its end
; @retval  eax  sum
;
Add_Up:
.Add_Up_Start:
  xor       eax, eax                                            ; the sum begins at 0
  mov       r10, [Place_List+List.items]                        ; begin with the first thing
  mov       r11d, [Place_List+List.count]                       ; load the number of things
.Add_Up_Thing:
  mov       r8d, [r10+Place.type]                               ; load its type
  mov       r9, rcx                                             ; begin with the first pair
.Add_Up_Pair:
  cmp       [r9], r8d                                           ; is it this type?
  jne       .Add_Up_Next                                        ; branch if not
  add       eax, [r9+4]                                         ; add its points
.Add_Up_Next:
  add       r9, 8                                               ; go to the next pair
  cmp       r9, rdx                                             ; compare with the end
  jb        .Add_Up_Pair                                        ; repeat for the whole table
  add       r10, Place_size                                     ; go to the next thing
  dec       r11d                                                ; one less to do
  jnz       .Add_Up_Thing                                       ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Adds up both sides of the fight.
;
; @details 50 bullets with 9 points are there at the start.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [File_Map]                                     ; expect our own map
  cmp       ecx, 2                                              ; was a file named?
  jb        .main_Open                                          ; branch if not
  mov       r12, [rdx+8]                                        ; load its name
.main_Open:
  mov       rcx, r12                                            ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
  lea       rcx, [Needed]                                       ; load the table
  lea       rdx, [Needed_End]                                   ; load its end
  call      Add_Up                                              ; health of all enemies
  lea       rcx, [Form_Needed]                                  ; load address of the line
  mov       edx, eax                                            ; load the number
  call      printf                                              ; show the line
  lea       rcx, [Given]                                        ; load the table
  lea       rdx, [Given_End]                                    ; load its end
  call      Add_Up                                              ; damage of all bullets
  add       eax, 450                                            ; 50 bullets are there already
  lea       rcx, [Form_Given]                                   ; load address of the line
  mov       edx, eax                                            ; load the number
  call      printf                                              ; show the line
  jmp       .main_Pop_Registers                                 ; done
.main_Fault:
  lea       rcx, [Form_Fault]                                   ; load address of the text
  call      printf                                              ; say what is wrong
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
