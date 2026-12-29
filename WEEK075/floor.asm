;
; FILE: floor.asm
;
; DESCRIPTION:
; Solution: a floor made of lines.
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
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Floor", 0                                          ; title of the window
Mesh:
  dd        100.0                                               ; units between two lines
Edge:
  dd        1000.0                                              ; from the middle to the end
High:
  dd        60.0                                                ; height of the eye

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
; @brief   Shows a floor with 21 lines in each direction.
;
; @details All lines that go away from us meet at the horizon.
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
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Set_View                                            ; make the three arrows
  call      Draw_Grid                                           ; draw the floor
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
