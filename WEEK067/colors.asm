;
; FILE: colors.asm
;
; DESCRIPTION:
; Mixes colors out of red, green and blue.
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

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Colors", 0                                         ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws one column of one band.
;
; @details It uses the registers of main and goes to the next band.
;
; @param   ebx  brightness
; @param   r12d  color
; @param   r13d  number of the band
; @retval  r13d  number of the next band
;
Draw_Band:
.Draw_Band_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       ecx, [rbx+rbx+64]                                   ; every column has 2 pixels
  imul      edx, r13d, 80                                       ; every band has 80 pixels
  add       edx, 45                                             ; the first one begins here
  mov       r8d, 2                                              ; load the width
  mov       r9d, 70                                             ; load the height
  or        r12d, 0xFF000000                                    ; not transparent
  mov       [rsp+32], r12d                                      ; load the color
  call      DrawRectangle                                       ; draw the column
  inc       r13d                                                ; go to the next band
.Draw_Band_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws 256 columns, from black to a color.
;
; @details Four bands: red, green, blue and all three together.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  lea       r8, [Title]                                         ; load address of the title
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
  xor       r13d, r13d                                          ; begin with band 0
.main_Next:
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, NIGHT                                          ; load the color
  call      ClearBackground                                     ; fill the window
  xor       ebx, ebx                                            ; begin with brightness 0
.main_Column:
  mov       r12d, ebx                                           ; red is the lowest byte
  call      Draw_Band                                           ; band 0
  mov       r12d, ebx                                           ; load the brightness
  shl       r12d, 8                                             ; green is byte 1
  call      Draw_Band                                           ; band 1
  mov       r12d, ebx                                           ; load the brightness
  shl       r12d, 16                                            ; blue is byte 2
  call      Draw_Band                                           ; band 2
  imul      r12d, ebx, 0x010101                                 ; the same in all three bytes
  call      Draw_Band                                           ; band 3
  xor       r13d, r13d                                          ; back to the first band
  inc       ebx                                                 ; a little brighter
  cmp       ebx, 256                                            ; compare with the count
  jl        .main_Column                                        ; repeat for all
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
