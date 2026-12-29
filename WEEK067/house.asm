;
; FILE: house.asm
;
; DESCRIPTION:
; Draws a house out of simple shapes.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawCircle                                               ; draws a filled circle
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
RED                           equ 0xFF3C28E6                    ; warning red
GOLD                          equ 0xFF32BEFA                    ; warm yellow
GRAY                          equ 0xFF5A5446                    ; dark gray
WHITE                         equ 0xFFEEF0EB                    ; nearly white

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "House", 0                                          ; title of the window
Radius:
  dd        34.0                                                ; from the center to the edge

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a wall, a door, a window, the moon and the ground.
;
; @details What is drawn later covers what was drawn before.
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
  mov       ecx, 0                                              ; left edge
  mov       edx, 320                                            ; top edge
  mov       r8d, 640                                            ; width
  mov       r9d, 80                                             ; height
  mov       dword [rsp+32], GRAY                                ; the ground
  call      DrawRectangle                                       ; draw the box
  mov       ecx, 220                                            ; left edge
  mov       edx, 180                                            ; top edge
  mov       r8d, 200                                            ; width
  mov       r9d, 140                                            ; height
  mov       dword [rsp+32], RED                                 ; the wall
  call      DrawRectangle                                       ; draw the box
  mov       ecx, 250                                            ; left edge
  mov       edx, 240                                            ; top edge
  mov       r8d, 50                                             ; width
  mov       r9d, 80                                             ; height
  mov       dword [rsp+32], NIGHT                               ; the door
  call      DrawRectangle                                       ; draw the box
  mov       ecx, 340                                            ; left edge
  mov       edx, 210                                            ; top edge
  mov       r8d, 50                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GOLD                                ; the window
  call      DrawRectangle                                       ; draw the box
  mov       ecx, 540                                            ; column of the center
  mov       edx, 80                                             ; row of the center
  movss     xmm2, [Radius]                                      ; place 3: a float
  mov       r9d, WHITE                                          ; place 4: the moon
  call      DrawCircle                                          ; draw the moon
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
