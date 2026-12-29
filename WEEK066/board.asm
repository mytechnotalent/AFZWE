;
; FILE: board.asm
;
; DESCRIPTION:
; Draws a chessboard with two loops.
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
WHITE                         equ 0xFFEEF0EB                    ; nearly white
GRAY                          equ 0xFF5A5446                    ; dark gray

SIZE                          equ 44                            ; pixels of one field

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Board", 0                                          ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws 64 fields.
;
; @details A field is bright if row plus column is even.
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
  xor       ebx, ebx                                            ; begin with row 0
.main_Row:
  xor       r12d, r12d                                          ; begin with column 0
.main_Column:
  mov       eax, GRAY                                           ; expect a dark field
  lea       r10d, [rbx+r12]                                     ; row plus column
  test      r10d, 1                                             ; is it odd?
  jnz       .main_Draw                                          ; yes, it is dark
  mov       eax, WHITE                                          ; no, it is bright
.main_Draw:
  mov       [rsp+32], eax                                       ; load the color
  imul      ecx, r12d, SIZE                                     ; column in pixels
  add       ecx, 144                                            ; the board begins here
  imul      edx, ebx, SIZE                                      ; row in pixels
  add       edx, 24                                             ; the board begins here
  mov       r8d, SIZE                                           ; load the width
  mov       r9d, SIZE                                           ; load the height
  call      DrawRectangle                                       ; draw one field
  inc       r12d                                                ; go to the next column
  cmp       r12d, 8                                             ; compare with the count
  jl        .main_Column                                        ; repeat for the whole row
  inc       ebx                                                 ; go to the next row
  cmp       ebx, 8                                              ; compare with the count
  jl        .main_Row                                           ; repeat for all rows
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
