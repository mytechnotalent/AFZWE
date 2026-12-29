;
; FILE: header.asm
;
; DESCRIPTION:
; Reads the header and the directory of a WAD file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Load_File                                                ; loads a whole file into memory
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Form_Head:
  db        "%.4s with %d lumps, directory at %d", 10, 0        ; first line
Form_Lump:
  db        "%-8.8s  place %5d  size %5d", 10, 0                ; one line for each lump

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows what is in a WAD file.
;
; @details It works with the bytes of the file, without any table.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Load_File                                           ; load all bytes
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  mov       rbx, rax                                            ; keep the address
  mov       r12d, [rbx+4]                                       ; load the number of lumps
  mov       r13d, [rbx+8]                                       ; load the place of the directory
  lea       rcx, [Form_Head]                                    ; load address of the line
  mov       rdx, rbx                                            ; the first four letters
  mov       r8d, r12d                                           ; load the number
  mov       r9d, r13d                                           ; load the place
  call      printf                                              ; show the header
  add       r13, rbx                                            ; address of the first entry
.main_Next:
  lea       rcx, [Form_Lump]                                    ; load address of the line
  lea       rdx, [r13+8]                                        ; load address of the name
  mov       r8d, [r13]                                          ; load the place of the lump
  mov       r9d, [r13+4]                                        ; load its size
  call      printf                                              ; show the lump
  add       r13, 16                                             ; go to the next entry
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
