;
; FILE: make.asm
;
; DESCRIPTION:
; Solution: writes a WAD file of its own and reads it again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern fclose                                                   ; closes a file
extern Find_Lump                                                ; finds a lump by its name
extern fopen                                                    ; opens a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen
extern remove                                                   ; deletes a file

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Own:
  db        "mine.wad", 0                                       ; name of the new file
Mode:
  db        "wb", 0                                             ; write bytes
Own_Wad:
  db        "PWAD"                                              ; it adds something
  dd        1                                                   ; one lump
  dd        Own_Directory-Own_Wad                               ; place of the directory
Own_Lump:
  db        "Made by me, byte by byte."                         ; bytes of the lump
Own_Directory:
  dd        Own_Lump-Own_Wad                                    ; place of the lump
  dd        Own_Directory-Own_Lump                              ; its size
  db        "HELLO", 0, 0, 0                                    ; its name, eight bytes
Own_End:
Form:
  db        "%.*s", 10, 0                                       ; so many letters of a text
Hello:
  dq        "HELLO"                                             ; the name as one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Builds a WAD out of nothing but data.
;
; @details NASM calculates all places and sizes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [File_Own]                                     ; load the name of the file
  lea       rdx, [Mode]                                         ; load address of the mode
  call      fopen                                               ; make a new file
  test      rax, rax                                            ; did it work?
  jz        .main_Pop_Registers                                 ; branch if not
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Own_Wad]                                      ; load address of the bytes
  mov       edx, 1                                              ; one byte each
  mov       r8d, Own_End-Own_Wad                                ; load the number of bytes
  mov       r9, rbx                                             ; load the file
  call      fwrite                                              ; write all of them
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  lea       rcx, [File_Own]                                     ; load the name of the file
  call      Add_Wad                                             ; read it like every other WAD
  mov       rcx, [Hello]                                        ; load the name of the lump
  call      Find_Lump                                           ; find it
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rax+Lump.size]                                ; load the number of letters
  mov       r8, [rax+Lump.address]                              ; load address of the text
  call      printf                                              ; show it
  lea       rcx, [File_Own]                                     ; load the name of the file
  call      remove                                              ; this was only a test
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
