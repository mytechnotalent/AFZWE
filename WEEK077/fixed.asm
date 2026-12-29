;
; FILE: fixed.asm
;
; DESCRIPTION:
; Solution: Pack_Name makes large letters.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Find_Lump                                                ; finds a lump by its name
extern Pack_Name                                                ; packs a name into one number
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Wanted:
  db        "vertexes", 0                                       ; name of the lump
Form:
  db        "the map has %d bytes of corners", 10, 0            ; line if it is there
Text_None:
  db        "there is no such lump", 10, 0                      ; line if it isn't there

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Looks for the corners of the map.
;
; @details Now it doesn't matter how the name is written.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Wanted]                                       ; load address of the name
  call      Pack_Name                                           ; make it one number
  mov       rcx, rax                                            ; load the number
  call      Find_Lump                                           ; find the lump
  test      rax, rax                                            ; is it there?
  jz        .main_None                                          ; branch if not
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rax+Lump.size]                                ; load the size
  call      printf                                              ; show it
  jmp       .main_Pop_Registers                                 ; done
.main_None:
  lea       rcx, [Text_None]                                    ; load address of the line
  call      printf                                              ; say that it isn't there
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
