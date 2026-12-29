;
; FILE: wall.asm
;
; DESCRIPTION:
; Draws all walls of the map.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Length                                                   ; measures the length of an arrow
extern Line_List                                                ; all lines of the map
extern Pictures                                                 ; table with all pictures
extern rlBegin                                                  ; begins to take corners
extern rlColor4ub                                               ; takes the color of a corner
extern rlEnd                                                    ; ends the shape
extern rlSetTexture                                             ; chooses the picture
extern rlTexCoord2f                                             ; takes the place in the picture
extern rlVertex3f                                               ; takes the place of a corner

global Corners                                                  ; corners of the shape to draw
global Draw_Shape                                               ; draws the shape in Corners
global Draw_Walls                                               ; draws all walls of the map

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Corners:
  resb      MOST_CORNERS*Corner_size                            ; room for one shape
From_X:
  resd      1                                                   ; left end of the wall, X
From_Y:
  resd      1                                                   ; left end of the wall, Y
To_X:
  resd      1                                                   ; right end of the wall, X
To_Y:
  resd      1                                                   ; right end of the wall, Y
Start_U:
  resd      1                                                   ; first column of the picture
Wall_Length:
  resd      1                                                   ; length of the wall
Shine:
  resd      1                                                   ; light of the wall
Bottom:
  resd      1                                                   ; lower end of the piece
Top:
  resd      1                                                   ; upper end of the piece
Hook:
  resd      1                                                   ; height where the picture begins

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sends one corner to the card.
;
; @details First its place in the picture, then its place on the map.
;
; @param   rcx  address of the corner
; @retval  None
;
Put_Corner:
.Put_Corner_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the corner
  movss     xmm0, [rbx+Corner.u]                                ; load the place across
  movss     xmm1, [rbx+Corner.v]                                ; load the place down
  call      rlTexCoord2f                                        ; say it
  movss     xmm0, [rbx+Corner.x]                                ; load X
  movss     xmm1, [rbx+Corner.y]                                ; load Y
  movss     xmm2, [rbx+Corner.z]                                ; load the height
  call      rlVertex3f                                          ; now the corner is complete
.Put_Corner_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws the shape in Corners.
;
; @details It is cut into pieces with four corners, like a fan.
;
; @param   ecx  number of the picture
; @param   edx  number of corners
; @param   r8d  light from 0 to 255
; @retval  None
;
Draw_Shape:
.Draw_Shape_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  test      ecx, ecx                                            ; is there a picture?
  jz        .Draw_Shape_Pop_Registers                           ; branch if not
  mov       r12d, edx                                           ; keep the number of corners
  mov       r13d, r8d                                           ; keep the light
  shl       ecx, 5                                              ; 32 bytes for each picture
  lea       rbx, [Pictures]                                     ; load address of the table
  mov       ecx, [rbx+rcx+Picture.card]                         ; load the number of the card
  call      rlSetTexture                                        ; use this picture
  mov       ecx, 7                                              ; pieces with four corners
  call      rlBegin                                             ; begin
  mov       ecx, r13d                                           ; red
  mov       edx, r13d                                           ; green
  mov       r8d, r13d                                           ; blue
  mov       r9d, 255                                            ; not clear
  call      rlColor4ub                                          ; all corners get this color
  mov       ebx, 1                                              ; begin with corner 1
  dec       r12d                                                ; number of the last corner
.Draw_Shape_Next:
  cmp       ebx, r12d                                           ; is there a piece left?
  jae       .Draw_Shape_End                                     ; branch if not
  lea       rcx, [Corners]                                      ; every piece begins at corner 0
  call      Put_Corner                                          ; send it
  mov       ecx, ebx                                            ; load the next number
  call      Put_Number                                          ; send this corner
  lea       ecx, [rbx+1]                                        ; load the next number
  call      Put_Number                                          ; send this corner
  lea       ecx, [rbx+2]                                        ; load the next number
  cmp       ecx, r12d                                           ; is there such a corner?
  cmova     ecx, r12d                                           ; if not, take the last one twice
  call      Put_Number                                          ; send this corner
  add       ebx, 2                                              ; go on with the next piece
  jmp       .Draw_Shape_Next                                    ; repeat
.Draw_Shape_End:
  call      rlEnd                                               ; the shape is complete
.Draw_Shape_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Sends a corner by its number.
;
; @details It calculates the address and goes on in Put_Corner.
;
; @param   ecx  number
; @retval  None
;
Put_Number:
.Put_Number_Start:
  imul      ecx, ecx, Corner_size                               ; bytes before this corner
  lea       r10, [Corners]                                      ; load address of the first one
  add       rcx, r10                                            ; address of this one
  jmp       Put_Corner                                          ; its ret goes to our caller

;
; @brief   Fills in one corner of a wall.
;
; @details Rows of the picture count down from the hook.
;
; @param   rcx  address of the corner
; @param   rdx  address of X and Y
; @param   r8  address of the picture
; @param   xmm4  height
; @param   xmm5  place across
; @retval  None
;
Set_Corner:
.Set_Corner_Start:
  mov       rax, [rdx]                                          ; load X and Y at once
  mov       [rcx+Corner.x], rax                                 ; store both
  movss     [rcx+Corner.z], xmm4                                ; store the height
  movss     xmm0, [Hook]                                        ; load the start of the picture
  subss     xmm0, xmm4                                          ; how many rows below it?
  cvtsi2ss  xmm1, dword [r8+Picture.height]                     ; load the height of the picture
  divss     xmm0, xmm1                                          ; as a part of the picture
  movss     [rcx+Corner.v], xmm0                                ; store the place down
  cvtsi2ss  xmm1, dword [r8+Picture.width]                      ; load the width of the picture
  divss     xmm5, xmm1                                          ; as a part of the picture
  movss     [rcx+Corner.u], xmm5                                ; store the place across
  ret                                                           ; return to caller

;
; @brief   Draws one piece of a wall.
;
; @details Its place is in Bottom, Top and Hook.
;
; @param   ecx  number of the picture
; @retval  None
;
Draw_Piece:
.Draw_Piece_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12d, ecx                                           ; keep the number
  movss     xmm0, [Top]                                         ; load the upper end
  comiss    xmm0, [Bottom]                                      ; compare with the lower end
  jbe       .Draw_Piece_Pop_Registers                           ; branch if nothing is left
  mov       ebx, r12d                                           ; copy the number
  shl       rbx, 5                                              ; 32 bytes for each picture
  lea       r10, [Pictures]                                     ; load address of the table
  add       rbx, r10                                            ; address of this picture
  lea       rcx, [Corners]                                      ; corner 0 is at the bottom left
  lea       rdx, [From_X]                                       ; the left end
  mov       r8, rbx                                             ; load the picture
  movss     xmm4, [Bottom]                                      ; load the height
  movss     xmm5, [Start_U]                                     ; load the place across
  call      Set_Corner                                          ; fill it in
  lea       rcx, [Corners+Corner_size]                          ; corner 1 is at the top left
  lea       rdx, [From_X]                                       ; the left end
  mov       r8, rbx                                             ; load the picture
  movss     xmm4, [Top]                                         ; load the height
  movss     xmm5, [Start_U]                                     ; load the place across
  call      Set_Corner                                          ; fill it in
  lea       rcx, [Corners+Corner_size*2]                        ; corner 2 is at the top right
  lea       rdx, [To_X]                                         ; the right end
  mov       r8, rbx                                             ; load the picture
  movss     xmm4, [Top]                                         ; load the height
  movss     xmm5, [Start_U]                                     ; load the place across
  addss     xmm5, [Wall_Length]                                 ; the whole wall further
  call      Set_Corner                                          ; fill it in
  lea       rcx, [Corners+Corner_size*3]                        ; corner 3 is at the bottom right
  lea       rdx, [To_X]                                         ; the right end
  mov       r8, rbx                                             ; load the picture
  movss     xmm4, [Bottom]                                      ; load the height
  movss     xmm5, [Start_U]                                     ; load the place across
  addss     xmm5, [Wall_Length]                                 ; the whole wall further
  call      Set_Corner                                          ; fill it in
  mov       ecx, r12d                                           ; load the number of the picture
  mov       edx, 4                                              ; four corners
  mov       r8d, [Shine]                                        ; load the light
  call      Draw_Shape                                          ; draw it
.Draw_Piece_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Gives the height of a picture.
;
; @details It is the same in points and in units of the map.
;
; @param   ecx  number of the picture
; @retval  xmm0  height
;
High:
.High_Start:
  shl       ecx, 5                                              ; 32 bytes for each picture
  lea       r10, [Pictures]                                     ; load address of the table
  cvtsi2ss  xmm0, dword [r10+rcx+Picture.height]                ; make it a float
  ret                                                           ; return to caller

;
; @brief   Draws a wall without an opening.
;
; @details It goes from the floor to the ceiling.
;
; @param   rcx  address of the line
; @param   rdx  address of the side
; @retval  None
;
Draw_Closed:
.Draw_Closed_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the line
  mov       r12, rdx                                            ; keep the side
  mov       r10, [r12+Side.sector]                              ; load the room
  movss     xmm1, [r10+Sector.floor]                            ; load the floor
  movss     [Bottom], xmm1                                      ; the piece begins there
  movss     xmm2, [r10+Sector.ceiling]                          ; load the ceiling
  movss     [Top], xmm2                                         ; the piece ends there
  movss     [Hook], xmm2                                        ; it hangs from the ceiling
  test      dword [rbx+Line.flags], LINE_LOW_FREE               ; should it stand on the floor?
  jz        .Draw_Closed_Shift                                  ; branch if not
  mov       ecx, [r12+Side.middle]                              ; load the picture
  call      High                                                ; how high is it?
  addss     xmm0, [Bottom]                                      ; this much above the floor
  movss     [Hook], xmm0                                        ; it begins there
.Draw_Closed_Shift:
  movss     xmm0, [Hook]                                        ; load the start of the picture
  addss     xmm0, [r12+Side.y]                                  ; move it as the map says
  movss     [Hook], xmm0                                        ; store it
  mov       ecx, [r12+Side.middle]                              ; load the picture
  call      Draw_Piece                                          ; draw it
.Draw_Closed_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws the piece above an opening.
;
; @details The room behind has a lower ceiling.
;
; @param   rcx  address of the line
; @param   rdx  address of the side
; @param   r8  address of the room behind
; @retval  None
;
Draw_Upper:
.Draw_Upper_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the line
  mov       r12, rdx                                            ; keep the side
  movss     xmm1, [r8+Sector.ceiling]                           ; load the ceiling behind
  movss     [Bottom], xmm1                                      ; the piece begins there
  mov       r10, [r12+Side.sector]                              ; load our room
  movss     xmm2, [r10+Sector.ceiling]                          ; load our ceiling
  movss     [Top], xmm2                                         ; the piece ends there
  movss     [Hook], xmm2                                        ; expect it to hang from there
  test      dword [rbx+Line.flags], LINE_TOP_FREE               ; is that right?
  jnz       .Draw_Upper_Shift                                   ; branch if it is
  mov       ecx, [r12+Side.upper]                               ; load the picture
  call      High                                                ; how high is it?
  addss     xmm0, [Bottom]                                      ; this much above the opening
  movss     [Hook], xmm0                                        ; so a door takes its picture along
.Draw_Upper_Shift:
  movss     xmm0, [Hook]                                        ; load the start of the picture
  addss     xmm0, [r12+Side.y]                                  ; move it as the map says
  movss     [Hook], xmm0                                        ; store it
  mov       ecx, [r12+Side.upper]                               ; load the picture
  call      Draw_Piece                                          ; draw it
.Draw_Upper_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws the piece below an opening.
;
; @details It is the front of a step.
;
; @param   rcx  address of the line
; @param   rdx  address of the side
; @param   r8  address of the room behind
; @retval  None
;
Draw_Lower:
.Draw_Lower_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10, [rdx+Side.sector]                              ; load our room
  movss     xmm1, [r10+Sector.floor]                            ; load our floor
  movss     [Bottom], xmm1                                      ; the piece begins there
  movss     xmm2, [r8+Sector.floor]                             ; load the floor behind
  movss     [Top], xmm2                                         ; the piece ends there
  test      dword [rcx+Line.flags], LINE_LOW_FREE               ; does the picture stay in place?
  jz        .Draw_Lower_Shift                                   ; branch if not
  movss     xmm2, [r10+Sector.ceiling]                          ; then it hangs from our ceiling
.Draw_Lower_Shift:
  addss     xmm2, [rdx+Side.y]                                  ; move it as the map says
  movss     [Hook], xmm2                                        ; the picture begins there
  mov       ecx, [rdx+Side.lower]                               ; load the picture
  call      Draw_Piece                                          ; draw it
.Draw_Lower_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws a picture in an opening, such as a grate.
;
; @details It never repeats from top to bottom.
;
; @param   rcx  address of the line
; @param   rdx  address of the side
; @param   r8  address of the room behind
; @retval  None
;
Draw_Middle:
.Draw_Middle_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  cmp       dword [rdx+Side.middle], 0                          ; is there a picture?
  je        .Draw_Middle_Pop_Registers                          ; branch if not
  mov       rbx, rdx                                            ; keep the side
  mov       r10, [rbx+Side.sector]                              ; load our room
  movss     xmm1, [r10+Sector.floor]                            ; load our floor
  maxss     xmm1, [r8+Sector.floor]                             ; the higher floor counts
  movss     xmm2, [r10+Sector.ceiling]                          ; load our ceiling
  minss     xmm2, [r8+Sector.ceiling]                           ; the lower ceiling counts
  movaps    xmm3, xmm2                                          ; it hangs from the top
  addss     xmm3, [rbx+Side.y]                                  ; move it as the map says
  movss     [Hook], xmm3                                        ; the picture begins there
  minss     xmm2, xmm3                                          ; no higher than the picture
  movss     [Top], xmm2                                         ; store the upper end
  mov       ecx, [rbx+Side.middle]                              ; load the picture
  call      High                                                ; how high is it?
  subss     xmm3, xmm0                                          ; the lower end of the picture
  maxss     xmm1, xmm3                                          ; no lower than the picture
  movss     [Bottom], xmm1                                      ; store the lower end
  mov       ecx, [rbx+Side.middle]                              ; load the picture
  call      Draw_Piece                                          ; draw it
.Draw_Middle_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws what one side of a line shows.
;
; @details Both ends of the wall must be in From_X to To_Y.
;
; @param   rcx  address of the line
; @param   rdx  address of the side
; @param   r8  address of the other side, or 0
; @retval  None
;
Draw_Side:
.Draw_Side_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the line
  mov       r12, rdx                                            ; keep the side
  mov       r13, r8                                             ; keep the other side
  mov       eax, [r12+Side.x]                                   ; load how far the picture moves
  mov       [Start_U], eax                                      ; the wall begins there
  mov       r10, [r12+Side.sector]                              ; load the room
  mov       eax, [r10+Sector.light]                             ; load its light
  mov       [Shine], eax                                        ; all pieces get it
  movss     xmm0, [To_X]                                        ; load the right end
  subss     xmm0, [From_X]                                      ; way from the left end, X
  movss     xmm1, [To_Y]                                        ; load the right end
  subss     xmm1, [From_Y]                                      ; way from the left end, Y
  call      Length                                              ; how long is the wall?
  movss     [Wall_Length], xmm0                                 ; keep it
  test      r13, r13                                            ; is there a room behind?
  jnz       .Draw_Side_Open                                     ; branch if there is
  mov       rcx, rbx                                            ; load the line
  mov       rdx, r12                                            ; load the side
  call      Draw_Closed                                         ; draw the whole wall
  jmp       .Draw_Side_Pop_Registers                            ; done
.Draw_Side_Open:
  mov       r13, [r13+Side.sector]                              ; load the room behind
  mov       rcx, rbx                                            ; load the line
  mov       rdx, r12                                            ; load the side
  mov       r8, r13                                             ; load the room behind
  call      Draw_Upper                                          ; draw what is above
  mov       rcx, rbx                                            ; load the line
  mov       rdx, r12                                            ; load the side
  mov       r8, r13                                             ; load the room behind
  call      Draw_Lower                                          ; draw what is below
  mov       rcx, rbx                                            ; load the line
  mov       rdx, r12                                            ; load the side
  mov       r8, r13                                             ; load the room behind
  call      Draw_Middle                                         ; draw what is between them
.Draw_Side_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws all walls of the map.
;
; @details Every line shows its right side, and its left side if it has one.
;
; @param   None
; @retval  None
;
Draw_Walls:
.Draw_Walls_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, [Line_List+List.items]                         ; begin with the first line
  mov       r12d, [Line_List+List.count]                        ; load the number of lines
.Draw_Walls_Next:
  mov       rax, [rbx+Line.x1]                                  ; load the start
  mov       [From_X], rax                                       ; from the right side it is left
  mov       rax, [rbx+Line.x2]                                  ; load the end
  mov       [To_X], rax                                         ; from the right side it is right
  mov       rcx, rbx                                            ; load the line
  mov       rdx, [rbx+Line.front]                               ; load the right side
  mov       r8, [rbx+Line.back]                                 ; load the other one
  call      Draw_Side                                           ; draw it
  mov       rdx, [rbx+Line.back]                                ; load the left side
  test      rdx, rdx                                            ; is there one?
  jz        .Draw_Walls_Skip                                    ; branch if not
  mov       rax, [rbx+Line.x2]                                  ; now all is the other way round
  mov       [From_X], rax                                       ; the end is left
  mov       rax, [rbx+Line.x1]                                  ; load the start
  mov       [To_X], rax                                         ; the start is right
  mov       rcx, rbx                                            ; load the line
  mov       r8, [rbx+Line.front]                                ; load the other side
  call      Draw_Side                                           ; draw it
.Draw_Walls_Skip:
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Draw_Walls_Next                                    ; repeat for all
.Draw_Walls_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
