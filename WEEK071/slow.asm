;
; FILE: slow.asm
;
; DESCRIPTION:
; A clock that runs at half speed.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawText                                                 ; draws text
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern sprintf                                                  ; writes text into memory
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Clock", 0                                          ; title of the window
Form:
  db        "%d seconds", 0                                     ; line for the number
Slow:
  dd        0.5                                                 ; half of the speed
Seconds:
  dd        0.0                                                 ; seconds since the start

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Written:
  resb      32                                                  ; room for the finished line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the seconds of all pictures.
;
; @details Step comes from the engine. It is the time of one picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  movss     xmm0, [Seconds]                                     ; load the seconds so far
  movss     xmm1, [Step]                                        ; load the time of this picture
  mulss     xmm1, [Slow]                                        ; take only half of it
  addss     xmm0, xmm1                                          ; add it
  movss     [Seconds], xmm0                                     ; store them
  cvttss2si r8d, xmm0                                           ; only whole seconds
  lea       rcx, [Written]                                      ; load address of the room
  lea       rdx, [Form]                                         ; load address of the form
  call      sprintf                                             ; write the line into memory
  lea       rcx, [Written]                                      ; load address of the text
  mov       edx, 230                                            ; load X
  mov       r8d, 180                                            ; load Y
  mov       r9d, 30                                             ; load the size
  mov       dword [rsp+32], WHITE                               ; load the color
  call      DrawText                                            ; draw the text
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
