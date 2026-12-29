;
; FILE: kinds.asm
;
; DESCRIPTION:
; Solution: counts the pictures and sounds of Freedoom.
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
Form:
  db        "%d sounds, %d lumps without bytes", 10, 0          ; the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts lumps whose names begin with DS, and empty ones.
;
; @details The first two letters are the lowest two bytes of the name.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       r10, [Lumps]                                        ; begin with the first entry
  mov       r11d, [Lump_Count]                                  ; load the number of lumps
  xor       edx, edx                                            ; no sounds so far
  xor       r8d, r8d                                            ; no empty lumps so far
.main_Next:
  cmp       word [r10+Lump.name], 'DS'                          ; does the name begin with DS?
  jne       .main_Empty                                         ; branch if not
  inc       edx                                                 ; count the sound
.main_Empty:
  cmp       dword [r10+Lump.size], 0                            ; is the lump empty?
  jne       .main_Skip                                          ; branch if not
  inc       r8d                                                 ; count it
.main_Skip:
  add       r10, Lump_size                                      ; go to the next entry
  dec       r11d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
  lea       rcx, [Form]                                         ; load address of the line
  call      printf                                              ; show the result
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
