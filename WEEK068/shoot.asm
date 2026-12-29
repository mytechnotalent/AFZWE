;
; FILE: shoot.asm
;
; DESCRIPTION:
; Shoots five times per second while space is held.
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
extern IsKeyDown                                                ; asks if a key is held down
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
GOLD                          equ 0xFF32BEFA                    ; warm yellow
SPACE                         equ 32                            ; number of the key
MOST                          equ 8                             ; places for bullets

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Shoot", 0                                          ; title of the window
Pause_Left:
  dd        0.0                                                 ; seconds until the next shot
Pause_Full:
  dd        0.2                                                 ; seconds between two shots
Fast:
  dd        400.0                                               ; pixels per second
Start:
  dd        330.0                                               ; row in which a bullet begins

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bullets:
  resd      MOST                                                ; one row for each bullet

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a new bullet into the first free place.
;
; @details If no place is free, nothing happens.
;
; @param   None
; @retval  None
;
Shoot:
.Shoot_Start:
  lea       rax, [Bullets]                                      ; load address of the list
  xor       r10d, r10d                                          ; begin with place 0
.Shoot_Search:
  cmp       dword [rax+r10*4], 0                                ; is this place free?
  je        .Shoot_Found                                        ; yes, take it
  inc       r10d                                                ; go to the next place
  cmp       r10d, MOST                                          ; compare with the count
  jl        .Shoot_Search                                       ; repeat for all
  ret                                                           ; no place, return to caller
.Shoot_Found:
  movss     xmm0, [Start]                                       ; load the first row
  movss     [rax+r10*4], xmm0                                   ; the bullet begins here
  ret                                                           ; return to caller

;
; @brief   Moves all bullets up and draws them.
;
; @details A bullet above the window gives its place back.
;
; @param   None
; @retval  None
;
Move_Bullets:
.Move_Bullets_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with place 0
.Move_Bullets_Next:
  lea       rax, [Bullets]                                      ; load address of the list
  cmp       dword [rax+rbx*4], 0                                ; is this place free?
  je        .Move_Bullets_Skip                                  ; yes, go on
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Fast]                                        ; the way in this picture
  lea       rax, [Bullets]                                      ; load address of the list
  movss     xmm1, [rax+rbx*4]                                   ; load the row
  subss     xmm1, xmm0                                          ; up means smaller
  xorps     xmm0, xmm0                                          ; the upper edge is 0
  maxss     xmm1, xmm0                                          ; 0 means free again
  movss     [rax+rbx*4], xmm1                                   ; keep the row
  mov       ecx, 316                                            ; load the column
  cvttss2si edx, xmm1                                           ; row in whole pixels
  mov       r8d, 8                                              ; load the width
  mov       r9d, 20                                             ; load the height
  mov       dword [rsp+32], GOLD                                ; load the color
  call      DrawRectangle                                       ; draw the bullet
.Move_Bullets_Skip:
  inc       ebx                                                 ; go to the next place
  cmp       ebx, MOST                                           ; compare with the count
  jl        .Move_Bullets_Next                                  ; repeat for all
.Move_Bullets_Pop_Registers:
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   A timer decides when the next shot is allowed.
;
; @details The timer runs down to 0 and waits there.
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
  movss     xmm1, [Pause_Left]                                  ; load the timer
  subss     xmm1, xmm0                                          ; the time goes by
  xorps     xmm0, xmm0                                          ; load 0
  maxss     xmm1, xmm0                                          ; not below 0
  movss     [Pause_Left], xmm1                                  ; keep it
  mov       ecx, SPACE                                          ; load the key
  call      IsKeyDown                                           ; is it held down?
  test      al, al                                              ; is the answer no?
  jz        .main_Draw                                          ; yes, no shot
  xorps     xmm0, xmm0                                          ; load 0
  ucomiss   xmm0, [Pause_Left]                                  ; is the timer at 0?
  jne       .main_Draw                                          ; no, wait
  call      Shoot                                               ; shoot
  movss     xmm0, [Pause_Full]                                  ; load the full time
  movss     [Pause_Left], xmm0                                  ; the timer starts again
.main_Draw:
  call      Move_Bullets                                        ; move and draw all bullets
  mov       ecx, 300                                            ; left edge
  mov       edx, 350                                            ; top edge
  mov       r8d, 40                                             ; width
  mov       r9d, 30                                             ; height
  mov       dword [rsp+32], GREEN                               ; color
  call      DrawRectangle                                       ; draw the player
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
