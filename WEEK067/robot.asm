;
; FILE: robot.asm
;
; DESCRIPTION:
; Draws a picture from a list of boxes.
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
GREEN                         equ 0xFF88FF39                    ; bright green
RED                           equ 0xFF3C28E6                    ; warning red
GRAY                          equ 0xFF5A5446                    ; dark gray

struc Box                                                       ; one box of a picture
.left:
  resd      1                                                   ; left edge
.top:
  resd      1                                                   ; top edge
.width:
  resd      1                                                   ; width
.height:
  resd      1                                                   ; height
.color:
  resd      1                                                   ; color
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Robot", 0                                          ; title of the window
Boxes:
  dd        270, 60, 100, 20, GREEN                             ; the head
  dd        250, 80, 140, 80, GREEN                             ; the face
  dd        275, 105, 25, 20, NIGHT                             ; left eye
  dd        340, 105, 25, 20, NIGHT                             ; right eye
  dd        280, 140, 80, 8, NIGHT                              ; the mouth
  dd        230, 170, 180, 110, GRAY                            ; the body
  dd        295, 200, 50, 50, RED                               ; the light
  dd        250, 290, 40, 60, GRAY                              ; left leg
  dd        350, 290, 40, 60, GRAY                              ; right leg
Boxes_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws one box of the list.
;
; @details It loads the five fields and calls raylib.
;
; @param   rcx  address of the box
; @retval  None
;
Draw_Box:
.Draw_Box_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       rax, rcx                                            ; keep the address
  mov       ecx, [rax+Box.left]                                 ; load the left edge
  mov       edx, [rax+Box.top]                                  ; load the top edge
  mov       r8d, [rax+Box.width]                                ; load the width
  mov       r9d, [rax+Box.height]                               ; load the height
  mov       eax, [rax+Box.color]                                ; load the color
  mov       [rsp+32], eax                                       ; it is place 5
  call      DrawRectangle                                       ; draw the box
.Draw_Box_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws all boxes of a list.
;
; @details The picture is data. The code never changes.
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
  lea       rbx, [Boxes]                                        ; begin with the first box
.main_Box:
  mov       rcx, rbx                                            ; load address of the box
  call      Draw_Box                                            ; draw it
  add       rbx, Box_size                                       ; go to the next box
  lea       rax, [Boxes_End]                                    ; load address behind the list
  cmp       rbx, rax                                            ; compare both
  jb        .main_Box                                           ; repeat for all
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
