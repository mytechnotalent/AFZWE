;
; FILE: target.asm
;
; DESCRIPTION:
; Solution: a target with five rings.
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
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
RED                           equ 0xFF3C28E6                    ; warning red
WHITE                         equ 0xFFEEF0EB                    ; nearly white

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Target", 0                                         ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws five circles, the largest one first.
;
; @details Red and white take turns.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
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
  mov       ebx, 5                                              ; begin with the largest circle
.main_Ring:
  mov       r12d, RED                                           ; expect a red ring
  test      ebx, 1                                              ; is the number odd?
  jnz       .main_Draw                                          ; yes, it is red
  mov       r12d, WHITE                                         ; no, it is white
.main_Draw:
  imul      eax, ebx, 34                                        ; 34 pixels more for each ring
  mov       ecx, 320                                            ; column of the center
  mov       edx, 200                                            ; row of the center
  cvtsi2ss  xmm2, eax                                           ; place 3: the radius as a float
  mov       r9d, r12d                                           ; place 4: the color
  call      DrawCircle                                          ; draw the circle
  dec       ebx                                                 ; go to the next smaller one
  jnz       .main_Ring                                          ; repeat for all
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
