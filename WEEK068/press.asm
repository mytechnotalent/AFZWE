;
; FILE: press.asm
;
; DESCRIPTION:
; Two ways to ask for a key.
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
extern IsKeyDown                                                ; asks if a key is held down
extern IsKeyPressed                                             ; asks if a key was just pressed
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
GOLD                          equ 0xFF32BEFA                    ; warm yellow
SPACE                         equ 32                            ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Press", 0                                          ; title of the window
Held:
  dd        0                                                   ; pictures with the key down
Pressed:
  dd        0                                                   ; how often it was pressed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the space bar in two ways.
;
; @details The upper row counts pictures, the lower one counts presses.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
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
  mov       ecx, SPACE                                          ; load the key
  call      IsKeyDown                                           ; is it held down?
  movzx     eax, al                                             ; 0 or 1
  add       [Held], eax                                         ; count the picture
  mov       ecx, SPACE                                          ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  movzx     eax, al                                             ; 0 or 1
  add       [Pressed], eax                                      ; count the press
  xor       ebx, ebx                                            ; begin with mark 0
.main_Upper:
  cmp       ebx, [Held]                                         ; compare with the counter
  jge       .main_Upper_Done                                    ; all are drawn
  imul      ecx, ebx, 12                                        ; 12 pixels for each mark
  add       ecx, 40                                             ; the first one begins here
  mov       edx, 100                                            ; load the row
  mov       r8d, 8                                              ; load the width
  mov       r9d, 60                                             ; load the height
  mov       dword [rsp+32], GOLD                                ; load the color
  call      DrawRectangle                                       ; draw one mark
  inc       ebx                                                 ; go to the next one
  jmp       .main_Upper                                         ; repeat
.main_Upper_Done:
  xor       ebx, ebx                                            ; begin with mark 0
.main_Lower:
  cmp       ebx, [Pressed]                                      ; compare with the counter
  jge       .main_Lower_Done                                    ; all are drawn
  imul      ecx, ebx, 12                                        ; 12 pixels for each mark
  add       ecx, 40                                             ; the first one begins here
  mov       edx, 220                                            ; load the row
  mov       r8d, 8                                              ; load the width
  mov       r9d, 60                                             ; load the height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw one mark
  inc       ebx                                                 ; go to the next one
  jmp       .main_Lower                                         ; repeat
.main_Lower_Done:
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
