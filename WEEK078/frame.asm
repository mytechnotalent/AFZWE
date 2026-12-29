;
; FILE: frame.asm
;
; DESCRIPTION:
; The map stands up: every line becomes a frame.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Edge                                                ; draws a line between two places
extern Eye                                                      ; where the player looks from
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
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
  db        "Frame", 0                                          ; title of the window
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        580.0, 60.0, 56.0                                   ; X, Y and height
  dd        25.0                                                ; degrees where it looks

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
; @brief   Draws an edge between two corners of a wall.
;
; @details It fills both ends and calls Draw_Edge.
;
; @param   xmm0  X of one end
; @param   xmm1  Y of one end
; @param   xmm2  its height
; @param   xmm3  height of the other end
; @retval  None
;
Draw_Post:
.Draw_Post_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     [One_End], xmm0                                     ; X of one end
  movss     [One_End+4], xmm1                                   ; Y of one end
  movss     [One_End+8], xmm2                                   ; its height
  movss     [Other_End+8], xmm3                                 ; height of the other end
  lea       rcx, [One_End]                                      ; load one end
  lea       rdx, [Other_End]                                    ; load the other end
  mov       r8d, GREEN                                          ; load the color
  call      Draw_Edge                                           ; draw the edge
.Draw_Post_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws one line of the map as a frame.
;
; @details Below runs the floor, above the ceiling, and between them a post.
;
; @param   rcx  address of the line
; @retval  None
;
Draw_Wire:
.Draw_Wire_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the line
  mov       r12, [rbx+Line.front]                               ; load its right side
  mov       r12, [r12+Side.sector]                              ; load the room there
  mov       rax, [rbx+Line.x2]                                  ; load X and Y of the end
  mov       [Other_End], rax                                    ; store both
  movss     xmm0, [rbx+Line.x1]                                 ; load X of the start
  movss     xmm1, [rbx+Line.y1]                                 ; load Y of the start
  movss     xmm2, [r12+Sector.floor]                            ; load the floor
  movaps    xmm3, xmm2                                          ; it is equally high at both ends
  call      Draw_Post                                           ; draw the lower edge
  movss     xmm0, [rbx+Line.x1]                                 ; load X of the start
  movss     xmm1, [rbx+Line.y1]                                 ; load Y of the start
  movss     xmm2, [r12+Sector.ceiling]                          ; load the ceiling
  movaps    xmm3, xmm2                                          ; it is equally high at both ends
  call      Draw_Post                                           ; draw the upper edge
  mov       rax, [rbx+Line.x1]                                  ; load X and Y of the start
  mov       [Other_End], rax                                    ; now both ends are there
  movss     xmm0, [rbx+Line.x1]                                 ; load X of the start
  movss     xmm1, [rbx+Line.y1]                                 ; load Y of the start
  movss     xmm2, [r12+Sector.floor]                            ; load the floor
  movss     xmm3, [r12+Sector.ceiling]                          ; load the ceiling
  call      Draw_Post                                           ; draw the post
.Draw_Wire_Pop_Registers:
  add       rsp, 40                                             ; release the stack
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
  call      Draw_Wire                                           ; draw it
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Draw_All_Lines_Next                                ; repeat for all
.Draw_All_Lines_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows a map as a frame of lines.
;
; @details Each line of the map becomes three edges.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
  call      Set_View                                            ; make the three arrows
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Draw_All_Lines                                      ; draw all lines
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
