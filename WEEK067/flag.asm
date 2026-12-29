;
; FILE: flag.asm
;
; DESCRIPTION:
; Solution: a flag with three stripes.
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
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
BLUE                          equ 0xFFE66E28                    ; strong blue
WHITE                         equ 0xFFEEF0EB                    ; nearly white
RED                           equ 0xFF3C28E6                    ; warning red

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Flag", 0                                           ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws three stripes one below the other.
;
; @details Each one has a third of the height.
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
  mov       ecx, 140                                            ; left edge
  mov       edx, 80                                             ; top edge
  mov       r8d, 360                                            ; width
  mov       r9d, 80                                             ; height
  mov       dword [rsp+32], BLUE                                ; first stripe
  call      DrawRectangle                                       ; draw the box
  mov       ecx, 140                                            ; left edge
  mov       edx, 160                                            ; top edge
  mov       r8d, 360                                            ; width
  mov       r9d, 80                                             ; height
  mov       dword [rsp+32], WHITE                               ; second stripe
  call      DrawRectangle                                       ; draw the box
  mov       ecx, 140                                            ; left edge
  mov       edx, 240                                            ; top edge
  mov       r8d, 360                                            ; width
  mov       r9d, 80                                             ; height
  mov       dword [rsp+32], RED                                 ; third stripe
  call      DrawRectangle                                       ; draw the box
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
