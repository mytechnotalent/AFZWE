;
; FILE: list.asm
;
; DESCRIPTION:
; Solution: tells rate and length of all sounds of the game.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern printf                                                   ; writes text on the screen
extern Read_Sound                                               ; reads the samples of a sound
extern Sound_Wave                                               ; samples as raylib wants them

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
Form:
  db        "%.8s  %5d per second  %6d samples", 10, 0          ; one line
  align     8                                                   ; begin at a multiple of 8
Names:
  dq        "DSPISTOL", "DSSHOTGN", "DSDOROPN", "DSITEMUP"      ; names
Names_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads four sounds without playing them.
;
; @details A name with eight letters has no 0 at the end, so %.8s.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rbx, [Names]                                        ; begin with the first name
.main_Next:
  mov       rcx, [rbx]                                          ; load the name
  call      Read_Sound                                          ; read the lump
  test      eax, eax                                            ; did it work?
  jz        .main_Skip                                          ; branch if not
  lea       rcx, [Form]                                         ; load address of the form
  mov       rdx, rbx                                            ; load address of the name
  mov       r8d, [Sound_Wave+4]                                 ; load the samples per second
  mov       r9d, [Sound_Wave]                                   ; load the number of samples
  call      printf                                              ; write the line
.main_Skip:
  add       rbx, 8                                              ; go to the next name
  lea       rax, [Names_End]                                    ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
