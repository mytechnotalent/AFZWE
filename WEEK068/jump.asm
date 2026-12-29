;
; FILE: jump.asm
;
; DESCRIPTION:
; A box jumps and falls down again.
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
extern IsKeyPressed                                             ; asks if a key was just pressed
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
GRAY                          equ 0xFF5A5446                    ; dark gray
SPACE                         equ 32                            ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Jump", 0                                           ; title of the window
Top:
  dd        280.0                                               ; row of the player
Speed:
  dd        0.0                                                 ; pixels per second, down is plus
Gravity:
  dd        1200.0                                              ; grows the speed each second
Jump:
  dd        -520.0                                              ; speed at the start of a jump
Ground:
  dd        280.0                                               ; row on the ground

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Space makes the player jump, gravity brings them back.
;
; @details First the speed changes, then the place.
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
  movss     xmm0, [Top]                                         ; load the row
  ucomiss   xmm0, [Ground]                                      ; is the player on the ground?
  jne       .main_Fall                                          ; no, no jump in the air
  mov       ecx, SPACE                                          ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Fall                                          ; yes, stay
  movss     xmm0, [Jump]                                        ; load the speed of a jump
  movss     [Speed], xmm0                                       ; up
.main_Fall:
  call      GetFrameTime                                        ; seconds since the last picture
  movss     xmm1, [Gravity]                                     ; load the gravity
  mulss     xmm1, xmm0                                          ; times the time
  addss     xmm1, [Speed]                                       ; the speed changes
  movss     [Speed], xmm1                                       ; keep it
  mulss     xmm1, xmm0                                          ; the way in this picture
  addss     xmm1, [Top]                                         ; the place changes
  ucomiss   xmm1, [Ground]                                      ; is it below the ground?
  jb        .main_Keep                                          ; no, still in the air
  movss     xmm1, [Ground]                                      ; stand on the ground
  mov       dword [Speed], 0                                    ; and stop falling
.main_Keep:
  movss     [Top], xmm1                                         ; keep the row
  mov       ecx, 0                                              ; left edge
  mov       edx, 320                                            ; top edge
  mov       r8d, 640                                            ; width
  mov       r9d, 80                                             ; height
  mov       dword [rsp+32], GRAY                                ; color
  call      DrawRectangle                                       ; draw the ground
  mov       ecx, 300                                            ; column
  cvttss2si edx, [Top]                                          ; row in whole pixels
  mov       r8d, 40                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the player
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
