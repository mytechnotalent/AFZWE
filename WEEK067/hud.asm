;
; FILE: hud.asm
;
; DESCRIPTION:
; Solution: a bar that shows the health.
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
extern DrawText                                                 ; draws text
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
RED                           equ 0xFF3C28E6                    ; warning red
GRAY                          equ 0xFF5A5446                    ; dark gray
WHITE                         equ 0xFFEEF0EB                    ; nearly white

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Health", 0                                         ; title of the window
Text:
  db        "HEALTH", 0                                         ; name of the bar
Health:
  dd        35                                                  ; from 0 to 100

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws the health of the player at the lower edge.
;
; @details Below 40 the bar is red.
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
  lea       rcx, [Text]                                         ; load address of the text
  mov       edx, 40                                             ; column
  mov       r8d, 340                                            ; row
  mov       r9d, 20                                             ; size of the letters
  mov       dword [rsp+32], WHITE                               ; color
  call      DrawText                                            ; draw the text
  mov       ecx, 150                                            ; left edge
  mov       edx, 340                                            ; top edge
  mov       r8d, 300                                            ; width
  mov       r9d, 20                                             ; height
  mov       dword [rsp+32], GRAY                                ; the empty bar
  call      DrawRectangle                                       ; draw the box
  mov       eax, GREEN                                          ; expect enough health
  cmp       dword [Health], 40                                  ; compare with the limit
  jge       .main_Bar                                           ; it is enough
  mov       eax, RED                                            ; it is low
.main_Bar:
  mov       [rsp+32], eax                                       ; load the color
  mov       ecx, 150                                            ; load the left edge
  mov       edx, 340                                            ; load the top edge
  imul      r8d, dword [Health], 3                              ; 3 pixels for each point
  mov       r9d, 20                                             ; load the height
  call      DrawRectangle                                       ; draw the full part
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
