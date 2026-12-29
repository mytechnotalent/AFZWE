;
; FILE: colors.asm
;
; DESCRIPTION:
; Shows the 256 colors of the game.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Find_Lump                                                ; finds a lump by its name
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "256 colors", 0                                     ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; here are the colors
  align     8                                                   ; begin at a multiple of 8
Name_Colors:
  dq        "PLAYPAL"                                           ; name of the lump

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws all colors as a board with 16 rows.
;
; @details Three bytes for each color: red, green and blue.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; load it
  mov       rcx, [Name_Colors]                                  ; load the name of the lump
  call      Find_Lump                                           ; find it
  test      rax, rax                                            ; is it there?
  jz        .main_Close                                         ; branch if not
  mov       rbx, [rax+Lump.address]                             ; keep the address of the bytes
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       r12d, r12d                                          ; begin with color 0
.main_Color:
  lea       eax, [r12+r12*2]                                    ; three bytes for each color
  movzx     r10d, byte [rbx+rax+2]                              ; load blue
  shl       r10d, 8                                             ; make room
  mov       r10b, [rbx+rax+1]                                   ; load green
  shl       r10d, 8                                             ; make room
  mov       r10b, [rbx+rax]                                     ; load red
  or        r10d, 0xFF000000                                    ; it is not clear
  mov       [rsp+32], r10d                                      ; the color is place 5
  mov       eax, r12d                                           ; copy the number
  and       eax, 15                                             ; its column
  imul      ecx, eax, 24                                        ; X of the box
  add       ecx, 128                                            ; the board is in the middle
  mov       eax, r12d                                           ; copy the number
  shr       eax, 4                                              ; its row
  imul      edx, eax, 24                                        ; Y of the box
  add       edx, 8                                              ; a little below the edge
  mov       r8d, 22                                             ; load the width
  mov       r9d, 22                                             ; load the height
  call      DrawRectangle                                       ; draw the box
  inc       r12d                                                ; go to the next color
  cmp       r12d, 256                                           ; compare with their number
  jb        .main_Color                                         ; repeat for all
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
