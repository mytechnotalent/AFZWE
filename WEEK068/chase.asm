;
; FILE: chase.asm
;
; DESCRIPTION:
; Solution: a guard follows the player.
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
RED                           equ 0xFF3C28E6                    ; warning red
LEFT                          equ 263                           ; number of the key
RIGHT                         equ 262                           ; number of the key
UP                            equ 265                           ; number of the key
DOWN                          equ 264                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Chase", 0                                          ; title of the window
Left:
  dd        300.0                                               ; column of the player
Top:
  dd        180.0                                               ; row of the player
Speed:
  dd        240.0                                               ; pixels per second
Last_Left:
  dd        600.0                                               ; last column that is allowed
Last_Top:
  dd        360.0                                               ; last row that is allowed
Guard:
  dd        40.0, 40.0                                          ; place of the guard
Guard_Speed:
  dd        120.0                                               ; pixels per second

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Side:
  resd      1                                                   ; direction to the side
Upward:
  resd      1                                                   ; direction up or down

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns two keys into a direction.
;
; @details If both are held, they cancel each other.
;
; @param   ecx  key for back
; @param   edx  key for forward
; @retval  xmm0  -1, 0 or 1
;
Read_Axis:
.Read_Axis_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, edx                                            ; keep the second key
  call      IsKeyDown                                           ; is the first key down?
  movzx     r12d, al                                            ; keep the answer, 0 or 1
  mov       ecx, ebx                                            ; load the second key
  call      IsKeyDown                                           ; is it down?
  movzx     eax, al                                             ; make it a dword
  sub       eax, r12d                                           ; forward minus back
  cvtsi2ss  xmm0, eax                                           ; make it a float
.Read_Axis_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves the guard one step to the player.
;
; @details Near the player it stops, so nothing is divided by 0.
;
; @param   None
; @retval  None
;
Move_Guard:
.Move_Guard_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Guard_Speed]                                 ; the way in this picture
  movss     xmm1, [Left]                                        ; load column of the player
  subss     xmm1, [Guard]                                       ; how far to the side?
  movss     xmm2, [Top]                                         ; load row of the player
  subss     xmm2, [Guard+4]                                     ; how far up or down?
  movss     xmm3, xmm1                                          ; copy the first way
  mulss     xmm3, xmm3                                          ; its square
  movss     xmm4, xmm2                                          ; copy the second way
  mulss     xmm4, xmm4                                          ; its square
  addss     xmm3, xmm4                                          ; add both squares
  sqrtss    xmm3, xmm3                                          ; the root is the distance
  ucomiss   xmm3, xmm0                                          ; is it less than one step?
  jbe       .Move_Guard_Pop_Registers                           ; yes, stop
  divss     xmm0, xmm3                                          ; which part of the way?
  mulss     xmm1, xmm0                                          ; this part to the side
  addss     xmm1, [Guard]                                       ; add it to the column
  movss     [Guard], xmm1                                       ; keep it
  mulss     xmm2, xmm0                                          ; this part up or down
  addss     xmm2, [Guard+4]                                     ; add it to the row
  movss     [Guard+4], xmm2                                     ; keep it
.Move_Guard_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   The guard always walks straight to the player.
;
; @details The way divided by the distance is a direction.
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
  mov       ecx, LEFT                                           ; load the first key
  mov       edx, RIGHT                                          ; load the second key
  call      Read_Axis                                           ; which direction?
  movss     [Side], xmm0                                        ; keep it
  mov       ecx, UP                                             ; load the first key
  mov       edx, DOWN                                           ; load the second key
  call      Read_Axis                                           ; which direction?
  movss     [Upward], xmm0                                      ; keep it
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  mulss     xmm0, [Side]                                        ; times the direction
  addss     xmm0, [Left]                                        ; add it to the place
  xorps     xmm1, xmm1                                          ; the first edge is 0
  maxss     xmm0, xmm1                                          ; not farther than that
  minss     xmm0, [Last_Left]                                   ; not farther than the last edge
  movss     [Left], xmm0                                        ; keep the place
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  mulss     xmm0, [Upward]                                      ; times the direction
  addss     xmm0, [Top]                                         ; add it to the place
  xorps     xmm1, xmm1                                          ; the first edge is 0
  maxss     xmm0, xmm1                                          ; not farther than that
  minss     xmm0, [Last_Top]                                    ; not farther than the last edge
  movss     [Top], xmm0                                         ; keep the place
  call      Move_Guard                                          ; the guard follows
  cvttss2si ecx, [Left]                                         ; column in whole pixels
  cvttss2si edx, [Top]                                          ; row in whole pixels
  mov       r8d, 40                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the player
  cvttss2si ecx, [Guard]                                        ; column in whole pixels
  cvttss2si edx, [Guard+4]                                      ; row in whole pixels
  mov       r8d, 40                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], RED                                 ; load the color
  call      DrawRectangle                                       ; draw the guard
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
