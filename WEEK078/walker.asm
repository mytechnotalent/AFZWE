;
; FILE: walker.asm
;
; DESCRIPTION:
; Solution: the player walks over the map.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern DrawLine                                                 ; draws a line
extern DrawRectangle                                            ; draws a filled box
extern IsKeyDown                                                ; asks if a key is held down
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_List                                               ; all things that the map asks for
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle
extern Step                                                     ; seconds since the last picture

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Map", 0                                            ; title of the window
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Left_Edge:
  dd        40.0                                                ; pixels free on the left
Lower_Edge:
  dd        380.0                                               ; here Y is 0
Small:
  dd        0.35                                                ; pixels for one unit of the map
Turn_Speed:
  dd        120.0                                               ; degrees in one second
Walk_Speed:
  dd        200.0                                               ; units in one second
Nose:
  dd        60.0                                                ; length of the line, in units

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Hero:
  resb      Place_size                                          ; the player
End_X:
  resd      1                                                   ; X of the end of the line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds a place of the map on the screen.
;
; @details North is up, as in the editor.
;
; @param   xmm0  X on the map
; @param   xmm1  Y on the map
; @retval  eax  X on the screen, r10d Y on the screen
;
Flat_Place:
.Flat_Place_Start:
  mulss     xmm0, [Small]                                       ; make it smaller
  addss     xmm0, [Left_Edge]                                   ; leave some room
  cvtss2si  eax, xmm0                                           ; X as a whole number
  mulss     xmm1, [Small]                                       ; make it smaller
  movss     xmm0, [Lower_Edge]                                  ; load the lower edge
  subss     xmm0, xmm1                                          ; the screen counts down
  cvtss2si  r10d, xmm0                                          ; Y as a whole number
  ret                                                           ; return to caller

;
; @brief   Draws one line of the map from above.
;
; @details A line with only one side is a wall.
;
; @param   rcx  address of the line
; @retval  None
;
Draw_Flat_Line:
.Draw_Flat_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the line
  movss     xmm0, [rbx+Line.x1]                                 ; load X of the start
  movss     xmm1, [rbx+Line.y1]                                 ; load Y of the start
  call      Flat_Place                                          ; where is it on the screen?
  mov       r12d, eax                                           ; keep X
  mov       r13d, r10d                                          ; keep Y
  movss     xmm0, [rbx+Line.x2]                                 ; load X of the end
  movss     xmm1, [rbx+Line.y2]                                 ; load Y of the end
  call      Flat_Place                                          ; where is it on the screen?
  mov       r11d, GREEN                                         ; expect a wall
  mov       r9d, GRAY                                           ; color of an open line
  cmp       qword [rbx+Line.back], 0                            ; is there a room behind it?
  cmovne    r11d, r9d                                           ; if so, one can look through
  mov       ecx, r12d                                           ; load X of the start
  mov       edx, r13d                                           ; load Y of the start
  mov       r8d, eax                                            ; load X of the end
  mov       r9d, r10d                                           ; load Y of the end
  mov       [rsp+32], r11d                                      ; the color is place 5
  call      DrawLine                                            ; draw the line
.Draw_Flat_Line_Pop_Registers:
  add       rsp, 48                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws every line of the map.
;
; @details The list knows where they are and how many.
;
; @param   None
; @retval  None
;
Draw_All_Lines:
.Draw_All_Lines_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, [Line_List+List.items]                         ; begin with the first line
  mov       r12d, [Line_List+List.count]                        ; load the number of lines
.Draw_All_Lines_Next:
  mov       rcx, rbx                                            ; load the line
  call      Draw_Flat_Line                                      ; draw it
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Draw_All_Lines_Next                                ; repeat for all
.Draw_All_Lines_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the map and a player that walks.
;
; @details Walls do not stop anybody yet.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  mov       r10, [Place_List+List.items]                        ; begin with the first thing
.main_Find:
  cmp       dword [r10+Place.type], 1                           ; is it the start of the player?
  je        .main_Copy                                          ; branch if it is
  add       r10, Place_size                                     ; go to the next thing
  jmp       .main_Find                                          ; repeat
.main_Copy:
  movups    xmm0, [r10]                                         ; load place, angle and type
  movups    [Hero], xmm0                                        ; the player begins there
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Draw_All_Lines                                      ; draw all lines
  mov       ecx, KEY_LEFT                                       ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Hero+Place.angle]                            ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Hero+Place.angle], xmm1                            ; store it
.main_Right:
  mov       ecx, KEY_RIGHT                                      ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Walk                                          ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Hero+Place.angle]                            ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Hero+Place.angle], xmm1                            ; store it
.main_Walk:
  mov       ecx, KEY_UP                                         ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Draw                                          ; branch if it is
  movss     xmm0, [Hero+Place.angle]                            ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Walk_Speed]                                  ; units in one second
  mulss     xmm0, [Step]                                        ; units in this picture
  addss     xmm0, [Hero+Place.x]                                ; add the old place
  movss     [Hero+Place.x], xmm0                                ; store it
  movss     xmm0, [Hero+Place.angle]                            ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Walk_Speed]                                  ; units in one second
  mulss     xmm0, [Step]                                        ; units in this picture
  addss     xmm0, [Hero+Place.y]                                ; add the old place
  movss     [Hero+Place.y], xmm0                                ; store it
.main_Draw:
  movss     xmm0, [Hero+Place.x]                                ; load X
  movss     xmm1, [Hero+Place.y]                                ; load Y
  call      Flat_Place                                          ; where is it on the screen?
  mov       ebx, eax                                            ; keep X
  mov       r12d, r10d                                          ; keep Y
  lea       ecx, [rbx-4]                                        ; its left edge
  lea       edx, [r12-4]                                        ; its top edge
  mov       r8d, 8                                              ; load the width
  mov       r9d, 8                                              ; load the height
  mov       dword [rsp+32], WHITE                               ; load the color
  call      DrawRectangle                                       ; draw the player
  movss     xmm0, [Hero+Place.angle]                            ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Nose]                                        ; as long as the line
  addss     xmm0, [Hero+Place.x]                                ; from the player
  movss     [End_X], xmm0                                       ; keep X of the end
  movss     xmm0, [Hero+Place.angle]                            ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Nose]                                        ; as long as the line
  addss     xmm0, [Hero+Place.y]                                ; from the player
  movaps    xmm1, xmm0                                          ; it is Y of the end
  movss     xmm0, [End_X]                                       ; load X of the end
  call      Flat_Place                                          ; where is it on the screen?
  mov       dword [rsp+32], WHITE                               ; load the color
  mov       r8d, eax                                            ; load X of the end
  mov       r9d, r10d                                           ; load Y of the end
  mov       ecx, ebx                                            ; load X of the player
  mov       edx, r12d                                           ; load Y of the player
  call      DrawLine                                            ; draw where it looks
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
