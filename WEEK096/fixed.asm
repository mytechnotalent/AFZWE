;
; FILE: fixed.asm
;
; DESCRIPTION:
; Solution: 128 is silence, so take it away first.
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
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Read_Sound                                               ; reads the samples of a sound
extern Show_Picture                                             ; shows the finished picture
extern Sound_Wave                                               ; samples as raylib wants them

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Scope", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
  align     8                                                   ; begin at a multiple of 8
My_Sound:
  dq        "DSPISTOL"                                          ; name of the sound

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a sound as a line.
;
; @details Each sample becomes one box. Silence is in the middle.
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
  mov       rcx, [My_Sound]                                     ; load the name
  call      Read_Sound                                          ; read the lump
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin at the left edge
.main_Sample:
  imul      eax, ebx, 8                                         ; eight samples for one column
  cmp       eax, [Sound_Wave]                                   ; is there such a sample?
  jae       .main_Column                                        ; branch if not
  mov       r10, [Sound_Wave+16]                                ; load address of the samples
  movzx     r12d, byte [r10+rax]                                ; load the sample
  sub       r12d, 128                                           ; silence is 128, so now it is 0
  neg       r12d                                                ; the window counts down
  add       r12d, HEIGHT/2                                      ; around the middle
  mov       dword [rsp+32], GREEN                               ; load the color
  mov       ecx, ebx                                            ; load X
  mov       edx, r12d                                           ; load Y
  mov       r8d, 2                                              ; load the width
  mov       r9d, 3                                              ; load the height
  call      DrawRectangle                                       ; draw the sample
.main_Column:
  inc       ebx                                                 ; go to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Sample                                        ; repeat for the whole width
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
