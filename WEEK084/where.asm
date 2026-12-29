;
; FILE: where.asm
;
; DESCRIPTION:
; Solution: tells the room and the height for some places.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Find_Room                                                ; finds the room at a place
extern Load_Map                                                 ; loads all lists of a map
extern Make_Floors                                              ; cuts the whole map into pieces
extern printf                                                   ; writes text on the screen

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
  db        "%5.0f %5.0f   floor %3.0f", 10, 0                  ; one line
Places:
  dd        96.0, 192.0, 880.0, 256.0                           ; X and Y of two places
  dd        880.0, 560.0, 880.0, 800.0                          ; two more
  dd        1264.0, 256.0, 1500.0, 200.0                        ; and the last two
Places_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for the room at six places.
;
; @details No window is needed. The cuts are only numbers.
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
  call      Make_Floors                                         ; cut the floors
  test      eax, eax                                            ; did it work?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       rbx, [Places]                                       ; begin with the first place
.main_Next:
  movss     xmm0, [rbx]                                         ; load X
  movss     xmm1, [rbx+4]                                       ; load Y
  call      Find_Room                                           ; which room is there?
  mov       r12, rax                                            ; keep the room
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [rbx+4]                                       ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [r12+Sector.floor]                            ; printf wants 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  call      printf                                              ; show the line
  add       rbx, 8                                              ; go to the next place
  lea       rax, [Places_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
