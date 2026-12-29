;
; FILE: lists.asm
;
; DESCRIPTION:
; Counts what is on a map.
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
extern Vertex_List                                              ; all corners of the map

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
Form:
  db        "%-8.8s %4d", 10, 0                                 ; name and number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows how long each list of the map is.
;
; @details The five lists lie one behind the other.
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
  test      eax, eax                                            ; did it work?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       rbx, [Vertex_List]                                  ; begin with the first list
  mov       r12d, 5                                             ; there are five lists
.main_Next:
  lea       rcx, [Form]                                         ; load address of the line
  lea       rdx, [rbx+List.name]                                ; load address of the name
  mov       r8d, [rbx+List.count]                               ; load the number of entries
  call      printf                                              ; show the line
  add       rbx, List_size                                      ; go to the next list
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
