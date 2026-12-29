;
; FILE: bars.asm
;
; DESCRIPTION:
; Solution: draws the times of the last 160 pictures as bars.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

BAR_COUNT                     equ 160                           ; number of bars

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Bars", 0                                           ; title of the window
Zoom:
  dd        6000.0                                              ; pixels for one second

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bars:
  resd      BAR_COUNT                                           ; seconds of each picture

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows how steady the pictures come.
;
; @details All bars are equally long if the computer has enough time.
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
  xor       r12d, r12d                                          ; begin with place 0
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  lea       r10, [Bars]                                         ; load address of the table
  mov       eax, [Step]                                         ; load the time of the picture
  mov       [r10+r12*4], eax                                    ; store it
  inc       r12d                                                ; go to the next place
  cmp       r12d, BAR_COUNT                                     ; compare with their number
  jb        .main_Draw                                          ; branch if there is room
  xor       r12d, r12d                                          ; begin again at place 0
.main_Draw:
  xor       ebx, ebx                                            ; begin with bar 0
.main_Bar:
  lea       r10, [Bars]                                         ; load address of the table
  movss     xmm0, [r10+rbx*4]                                   ; load one time
  mulss     xmm0, [Zoom]                                        ; as a number of pixels
  cvtss2si  eax, xmm0                                           ; as a whole number
  mov       dword [rsp+32], GREEN                               ; load the color
  mov       r9d, eax                                            ; load the height
  imul      ecx, ebx, 4                                         ; X is four times the number
  mov       edx, 100                                            ; load Y
  mov       r8d, 3                                              ; load the width
  call      DrawRectangle                                       ; draw the bar
  inc       ebx                                                 ; go to the next bar
  cmp       ebx, BAR_COUNT                                      ; compare with their number
  jb        .main_Bar                                           ; repeat for all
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
