;
; FILE: largest.asm
;
; DESCRIPTION:
; Solution: finds the largest lump of all.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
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
Form:
  db        "%.8s has %d bytes", 10, 0                          ; the winner

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares the sizes of all lumps.
;
; @details The largest one so far stays in a register.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  lea       rbx, [Lumps]                                        ; begin with the first entry
  mov       rax, rbx                                            ; it is the largest one so far
  mov       r12d, [Lump_Count]                                  ; load the number of lumps
.main_Next:
  mov       r10d, [rbx+Lump.size]                               ; load the size
  cmp       r10d, [rax+Lump.size]                               ; compare with the largest one
  cmova     rax, rbx                                            ; if it is larger, take this one
  add       rbx, Lump_size                                      ; go to the next entry
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
  lea       rcx, [Form]                                         ; load address of the line
  lea       rdx, [rax+Lump.name]                                ; load address of the name
  mov       r8d, [rax+Lump.size]                                ; load its size
  call      printf                                              ; show the winner
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
