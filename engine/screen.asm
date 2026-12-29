;
; FILE: screen.asm
;
; DESCRIPTION:
; Opens the window and runs the pictures.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern EndDrawing                                               ; shows the finished picture
extern GetFrameTime                                             ; gives the time of one picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global Step                                                     ; seconds since the last picture
global Sounds_Wanted                                            ; sounds that somebody asked for
global Open_Screen                                              ; opens the window
global Next_Picture                                             ; begins the next picture
global Show_Picture                                             ; shows the finished picture
global Close_Screen                                             ; closes the window

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Longest:
  dd        0.05                                                ; longest step in seconds

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Step:
  resd      1                                                   ; one float
Sounds_Wanted:
  resd      1                                                   ; one bit for each sound

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens the window.
;
; @details The size is in engine.inc. Everything else opens later.
;
; @param   rcx  title of the window
; @retval  None
;
Open_Screen:
.Open_Screen_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r8, rcx                                             ; the title is the third value
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
.Open_Screen_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Begins the next picture.
;
; @details It also measures the time. A long break counts only a little.
;
; @param   None
; @retval  eax  1 to go on, 0 if the window closes
;
Next_Picture:
.Next_Picture_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .Next_Picture_End                                   ; branch if it should
  call      GetFrameTime                                        ; how long was the last picture?
  minss     xmm0, [Longest]                                     ; never more than the longest step
  movss     [Step], xmm0                                        ; keep it for everybody
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, BLACK                                          ; load the color
  call      ClearBackground                                     ; fill the window
  mov       eax, 1                                              ; yes, go on
  jmp       .Next_Picture_Pop_Registers                         ; done
.Next_Picture_End:
  xor       eax, eax                                            ; no, this is the end
.Next_Picture_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shows the finished picture.
;
; @details It waits until the next one may begin.
;
; @param   None
; @retval  None
;
Show_Picture:
.Show_Picture_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      EndDrawing                                          ; show the picture and wait
.Show_Picture_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Closes the window.
;
; @details The system gets everything back.
;
; @param   None
; @retval  None
;
Close_Screen:
.Close_Screen_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      CloseWindow                                         ; close the window
.Close_Screen_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller
