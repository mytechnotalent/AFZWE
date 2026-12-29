;
; FILE: rooms.asm
;
; DESCRIPTION:
; Solution: shows all rooms of a map.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Load_Map                                                 ; loads all lists of a map
extern printf                                                   ; writes text on the screen
extern Sector_List                                              ; all rooms of the map

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Form_Rooms:
  db        "room %2d  floor %4d  ceiling %4d", 0               ; first half of a line
Form_Rest:
  db        "  light %3d  tag %d", 10, 0                        ; second half of a line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Goes through the list of rooms.
;
; @details The heights are floats, so they are turned into whole numbers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  mov       rbx, [Sector_List+List.items]                       ; begin with the first room
  xor       r12d, r12d                                          ; it has the number 0
.main_Next:
  lea       rcx, [Form_Rooms]                                   ; load address of the line
  mov       edx, r12d                                           ; load the number of the room
  cvtss2si  r8d, [rbx+Sector.floor]                             ; load the height of the floor
  cvtss2si  r9d, [rbx+Sector.ceiling]                           ; load the height of the ceiling
  call      printf                                              ; show the first half
  lea       rcx, [Form_Rest]                                    ; load address of the line
  mov       edx, [rbx+Sector.light]                             ; load the light
  mov       r8d, [rbx+Sector.tag]                               ; load the tag
  call      printf                                              ; show the second half
  add       rbx, Sector_size                                    ; go to the next room
  inc       r12d                                                ; count it
  cmp       r12d, [Sector_List+List.count]                      ; compare with their number
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
