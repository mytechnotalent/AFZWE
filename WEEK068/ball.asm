;
; FILE: ball.asm
;
; DESCRIPTION:
; A ball flies through the window and bounces.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern GetFrameTime                                             ; gives the time of one picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Ball", 0                                           ; title of the window
Left:
  dd        40.0                                                ; column of the ball
Speed:
  dd        300.0                                               ; pixels per second
Edge:
  dd        600.0                                               ; last column that is allowed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a ball with the same speed on every computer.
;
; @details The way is the speed times the time.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  lea       r8, [Title]                                         ; load address of the title
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
.main_Next:
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, NIGHT                                          ; load the color
  call      ClearBackground                                     ; fill the window
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  addss     xmm0, [Left]                                        ; add it to the place
  xorps     xmm1, xmm1                                          ; the left edge is 0
  ucomiss   xmm0, xmm1                                          ; is the ball too far left?
  jb        .main_Bounce                                        ; yes, turn around
  ucomiss   xmm0, [Edge]                                        ; is it too far right?
  jbe       .main_Keep                                          ; no, all is well
.main_Bounce:
  maxss     xmm0, xmm1                                          ; not farther than the left edge
  minss     xmm0, [Edge]                                        ; not farther than the right edge
  subss     xmm1, [Speed]                                       ; 0 minus the speed
  movss     [Speed], xmm1                                       ; turns it around
.main_Keep:
  movss     [Left], xmm0                                        ; keep the place
  cvttss2si ecx, [Left]                                         ; column in whole pixels
  mov       edx, 180                                            ; row
  mov       r8d, 40                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the ball
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
