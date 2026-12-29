;
; FILE: all.asm
;
; DESCRIPTION:
; Loads three WAD files and finds two maps with the same name.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Find_Lump                                                ; finds a lump by its name
extern Lump_Count                                               ; number of lumps in the table
extern Lumps                                                    ; table with all lumps
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Form_Count:
  db        "lumps so far: %d", 10, 0                           ; line after each file
Form_Map:
  db        "MAP01 is entry %d", 10, 0                          ; line for the map
  align     8                                                   ; begin at a multiple of 8
Map_Name:
  dq        "MAP01"                                             ; the name as one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows that the file loaded last wins.
;
; @details Freedoom has a MAP01, too, and the book has another one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [Form_Count]                                   ; load address of the line
  mov       edx, [Lump_Count]                                   ; load the number of lumps
  call      printf                                              ; show it
  mov       rcx, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       edx, eax                                            ; load it
  lea       rcx, [Form_Map]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [Form_Count]                                   ; load address of the line
  mov       edx, [Lump_Count]                                   ; load the number of lumps
  call      printf                                              ; show it
  mov       rcx, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       edx, eax                                            ; load it
  lea       rcx, [Form_Map]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  lea       rcx, [Form_Count]                                   ; load address of the line
  mov       edx, [Lump_Count]                                   ; load the number of lumps
  call      printf                                              ; show it
  mov       rcx, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       edx, eax                                            ; load it
  lea       rcx, [Form_Map]                                     ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
