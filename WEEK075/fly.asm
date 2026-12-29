;
; FILE: fly.asm
;
; DESCRIPTION:
; Solution: flies over the floor and around the cube.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Draw_Edge                                                ; draws a line between two places
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Step                                                     ; seconds since the last picture
extern To_Front                                                 ; arrow in front of the eye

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
  db        "Flight", 0                                         ; title of the window
Cube_Corners:
  dd        -50.0, -50.0, -50.0                                 ; corner 0, below
  dd        50.0, -50.0, -50.0                                  ; corner 1, below
  dd        50.0, 50.0, -50.0                                   ; corner 2, below
  dd        -50.0, 50.0, -50.0                                  ; corner 3, below
  dd        -50.0, -50.0, 50.0                                  ; corner 4, above
  dd        50.0, -50.0, 50.0                                   ; corner 5, above
  dd        50.0, 50.0, 50.0                                    ; corner 6, above
  dd        -50.0, 50.0, 50.0                                   ; corner 7, above
Cube_Edges:
  db        0, 1, 1, 2, 2, 3, 3, 0                              ; the lower square
  db        4, 5, 5, 6, 6, 7, 7, 4                              ; the upper square
  db        0, 4, 1, 5, 2, 6, 3, 7                              ; four edges between them
Mesh:
  dd        100.0                                               ; units between two lines
Edge:
  dd        1000.0                                              ; from the middle to the end
High:
  dd        60.0                                                ; height of the eye
Start:
  dd        -600.0                                              ; here the flight begins
Below:
  dd        -50.0                                               ; the cube stands on this floor
Turn_Speed:
  dd        90.0                                                ; degrees in one second
Fly_Speed:
  dd        200.0                                               ; units in one second

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
One_End:
  resd      3                                                   ; X, Y and height of one end
Other_End:
  resd      3                                                   ; X, Y and height of the other end

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a floor of lines.
;
; @details Each turn draws one line to the north and one to the east.
;
; @param   None
; @retval  None
;
Draw_Grid:
.Draw_Grid_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, -10                                            ; begin with line -10
.Draw_Grid_Next:
  cvtsi2ss  xmm0, ebx                                           ; load the number of the line
  mulss     xmm0, [Mesh]                                        ; as a place on the map
  movss     [One_End], xmm0                                     ; both ends have the same X
  movss     [Other_End], xmm0                                   ; so it goes to the north
  movss     xmm1, [Edge]                                        ; load the end of the floor
  movss     [Other_End+4], xmm1                                 ; one end is in the north
  xorps     xmm2, xmm2                                          ; load 0
  subss     xmm2, xmm1                                          ; the same in the south
  movss     [One_End+4], xmm2                                   ; the other end is there
  call      Draw_Grid_Line                                      ; draw it
  mov       eax, [One_End]                                      ; load the place of the line
  mov       r10d, [One_End+4]                                   ; load the end in the south
  mov       [One_End], r10d                                     ; now it is an end in the west
  mov       [One_End+4], eax                                    ; and the place is Y
  mov       r10d, [Other_End+4]                                 ; load the end in the north
  mov       [Other_End], r10d                                   ; now it is an end in the east
  mov       [Other_End+4], eax                                  ; and the place is Y
  call      Draw_Grid_Line                                      ; draw it
  inc       ebx                                                 ; go to the next line
  cmp       ebx, 10                                             ; compare with the last one
  jle       .Draw_Grid_Next                                     ; repeat for all
.Draw_Grid_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws the line between One_End and Other_End.
;
; @details Their heights never change.
;
; @param   None
; @retval  None
;
Draw_Grid_Line:
.Draw_Grid_Line_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [One_End]                                      ; load one end
  lea       rdx, [Other_End]                                    ; load the other end
  mov       r8d, GRAY                                           ; load the color
  call      Draw_Edge                                           ; draw it
.Draw_Grid_Line_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws a body made of edges.
;
; @details An edge is a pair of numbers, one for each corner.
;
; @param   rcx  address of the corners
; @param   rdx  address of the edges
; @param   r8d  number of edges
; @retval  None
;
Draw_Edges:
.Draw_Edges_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the corners
  mov       r12, rdx                                            ; keep the edges
  mov       r13d, r8d                                           ; keep their number
.Draw_Edges_Next:
  movzx     eax, byte [r12]                                     ; load the first corner
  imul      eax, eax, 12                                        ; 12 bytes for each corner
  movzx     r10d, byte [r12+1]                                  ; load the second corner
  imul      r10d, r10d, 12                                      ; 12 bytes for each corner
  lea       rcx, [rbx+rax]                                      ; address of the first corner
  lea       rdx, [rbx+r10]                                      ; address of the second corner
  mov       r8d, GREEN                                          ; load the color
  call      Draw_Edge                                           ; draw the edge
  add       r12, 2                                              ; go to the next edge
  dec       r13d                                                ; one less to do
  jnz       .Draw_Edges_Next                                    ; repeat for all
.Draw_Edges_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Flies with the arrow keys.
;
; @details The arrow to the front says where one step goes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  mov       eax, [High]                                         ; load the height
  mov       [Eye+8], eax                                        ; the eye is there
  mov       eax, [Start]                                        ; load the place
  mov       [Eye], eax                                          ; the flight begins there
  mov       eax, [Below]                                        ; load the height of the floor
  mov       [One_End+8], eax                                    ; one end is there
  mov       [Other_End+8], eax                                  ; and the other one, too
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       ecx, KEY_LEFT                                       ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Right:
  mov       ecx, KEY_RIGHT                                      ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Fly                                           ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Fly:
  mov       ecx, KEY_UP                                         ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Draw                                          ; branch if it is
  movss     xmm2, [Fly_Speed]                                   ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  movss     xmm0, [To_Front]                                    ; X of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye]                                         ; add the old place
  movss     [Eye], xmm0                                         ; store it
  movss     xmm0, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye+4]                                       ; add the old place
  movss     [Eye+4], xmm0                                       ; store it
.main_Draw:
  call      Set_View                                            ; make the three arrows
  call      Draw_Grid                                           ; draw the floor
  lea       rcx, [Cube_Corners]                                 ; load the corners
  lea       rdx, [Cube_Edges]                                   ; load the edges
  mov       r8d, 12                                             ; load the number of edges
  call      Draw_Edges                                          ; draw them
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
