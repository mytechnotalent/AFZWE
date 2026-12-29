;
; FILE: view.asm
;
; DESCRIPTION:
; Turns places on the map into places on the screen.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Cosine                                                   ; calculates the cosine of an angle
extern DrawLine                                                 ; draws a line
extern rlDisableBackfaceCulling                                 ; draws both sides of a shape
extern rlDisableDepthTest                                       ; draws over everything again
extern rlDrawRenderBatchActive                                  ; draws what is still waiting
extern rlEnableBackfaceCulling                                  ; draws only front sides again
extern rlEnableDepthTest                                        ; lets near things hide far ones
extern rlLoadIdentity                                           ; empties the table
extern rlMatrixMode                                             ; chooses one of the tables
extern rlMultMatrixf                                            ; loads our table
extern rlPopMatrix                                              ; brings the old table back
extern rlPushMatrix                                             ; keeps the table for later
extern Sine                                                     ; calculates the sine of an angle

global Eye                                                      ; where the player looks from
global Eye_Angle                                                ; where the player looks
global Eye_Tilt                                                 ; how far the player looks up
global To_Right                                                 ; arrow to the right of the eye
global To_Top                                                   ; arrow to the top of the eye
global To_Front                                                 ; arrow in front of the eye
global Set_View                                                 ; finds the three arrows of the eye
global To_Eye                                                   ; sees a place from the eye
global To_Screen                                                ; finds the point on the screen
global Draw_Edge                                                ; draws a line between two places
global Start_View                                               ; lets the card draw the view
global Stop_View                                                ; goes back to flat drawing

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Near_End:
  dd        4.0                                                 ; nothing nearer is drawn
Twice_Near:
  dd        8.0                                                 ; two times the near end
Half_Width:
  dd        320.0                                               ; half of WIDTH, also the zoom
Half_Height:
  dd        200.0                                               ; half of HEIGHT
Shape_Of_Window:
  dd        1.6                                                 ; WIDTH divided by HEIGHT
  align     16                                                  ; xorps needs a multiple of 16
Flip_Sign:
  dd        0x80000000, 0, 0, 0                                 ; only the bit of the sign

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Eye:
  resd      3                                                   ; X, Y and height
Eye_Angle:
  resd      1                                                   ; degrees, 0 is east, 90 north
Eye_Tilt:
  resd      1                                                   ; degrees
To_Right:
  resd      3                                                   ; X, Y and height, length 1
To_Top:
  resd      3                                                   ; X, Y and height, length 1
To_Front:
  resd      3                                                   ; X, Y and height, length 1
Turn_Sine:
  resd      1                                                   ; sine of the angle
Turn_Cosine:
  resd      1                                                   ; cosine of the angle
Tilt_Sine:
  resd      1                                                   ; sine of the tilt
Tilt_Cosine:
  resd      1                                                   ; cosine of the tilt
From_Here:
  resd      3                                                   ; one end, seen from the eye
To_There:
  resd      3                                                   ; other end of an edge
Tall:
  resd      3                                                   ; to the top, fit to the window
Table:
  resd      16                                                  ; four rows with four numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds the three arrows of the eye.
;
; @details Call it after the eye moved or turned.
;
; @param   None
; @retval  None
;
Set_View:
.Set_View_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm0, [Eye_Angle]                                   ; load the angle
  call      Sine                                                ; its sine
  movss     [Turn_Sine], xmm0                                   ; keep it
  movss     xmm0, [Eye_Angle]                                   ; load the angle
  call      Cosine                                              ; its cosine
  movss     [Turn_Cosine], xmm0                                 ; keep it
  movss     xmm0, [Eye_Tilt]                                    ; load the tilt
  call      Sine                                                ; its sine
  movss     [Tilt_Sine], xmm0                                   ; keep it
  movss     xmm0, [Eye_Tilt]                                    ; load the tilt
  call      Cosine                                              ; its cosine
  movss     [Tilt_Cosine], xmm0                                 ; keep it
  call      Set_Arrows                                          ; make the three arrows
.Set_View_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Makes three arrows from sine and cosine.
;
; @details All are one unit long and stand square on each other.
;
; @param   None
; @retval  None
;
Set_Arrows:
.Set_Arrows_Right:
  movss     xmm2, [Turn_Sine]                                   ; load the sine of the angle
  movss     xmm3, [Turn_Cosine]                                 ; load the cosine of the angle
  movss     [To_Right], xmm2                                    ; X to the right
  movaps    xmm0, xmm3                                          ; copy the cosine
  xorps     xmm0, [Flip_Sign]                                   ; turn its sign
  movss     [To_Right+4], xmm0                                  ; Y to the right
  mov       dword [To_Right+8], 0                               ; the head never leans
.Set_Arrows_Front:
  movaps    xmm0, xmm3                                          ; copy the cosine
  mulss     xmm0, [Tilt_Cosine]                                 ; shorter if the eye looks up
  movss     [To_Front], xmm0                                    ; X to the front
  movaps    xmm0, xmm2                                          ; copy the sine
  mulss     xmm0, [Tilt_Cosine]                                 ; shorter if the eye looks up
  movss     [To_Front+4], xmm0                                  ; Y to the front
  movss     xmm4, [Tilt_Sine]                                   ; load the sine of the tilt
  movss     [To_Front+8], xmm4                                  ; height to the front
.Set_Arrows_Top:
  xorps     xmm4, [Flip_Sign]                                   ; turn the sign
  mulss     xmm3, xmm4                                          ; the head goes back
  movss     [To_Top], xmm3                                      ; X to the top
  mulss     xmm2, xmm4                                          ; the head goes back
  movss     [To_Top+4], xmm2                                    ; Y to the top
  movss     xmm0, [Tilt_Cosine]                                 ; load the cosine of the tilt
  movss     [To_Top+8], xmm0                                    ; height to the top
  ret                                                           ; return to caller

;
; @brief   Sees a place from the eye.
;
; @details Each result is a dot product with one arrow of the eye.
;
; @param   xmm0  X of the place
; @param   xmm1  Y of the place
; @param   xmm2  height of the place
; @retval  xmm0  units to the right, xmm1 to the top, xmm2 to the front
;
To_Eye:
.To_Eye_Way:
  subss     xmm0, [Eye]                                         ; way from the eye, X
  subss     xmm1, [Eye+4]                                       ; way from the eye, Y
  subss     xmm2, [Eye+8]                                       ; way from the eye, height
.To_Eye_Front:
  movss     xmm3, [To_Front]                                    ; X of the arrow
  mulss     xmm3, xmm0                                          ; times X
  movss     xmm4, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm4, xmm1                                          ; times Y
  addss     xmm3, xmm4                                          ; add both
  movss     xmm4, [To_Front+8]                                  ; height of the arrow
  mulss     xmm4, xmm2                                          ; times the height
  addss     xmm3, xmm4                                          ; how far to the front
.To_Eye_Top:
  movss     xmm5, [To_Top]                                      ; X of the arrow
  mulss     xmm5, xmm0                                          ; times X
  movss     xmm4, [To_Top+4]                                    ; Y of the arrow
  mulss     xmm4, xmm1                                          ; times Y
  addss     xmm5, xmm4                                          ; add both
  mulss     xmm2, [To_Top+8]                                    ; height times height
  addss     xmm5, xmm2                                          ; how far to the top
.To_Eye_Right:
  mulss     xmm0, [To_Right]                                    ; X times X
  mulss     xmm1, [To_Right+4]                                  ; Y times Y
  addss     xmm0, xmm1                                          ; how far to the right
  movaps    xmm1, xmm5                                          ; load the second result
  movaps    xmm2, xmm3                                          ; load the third result
  ret                                                           ; return to caller

;
; @brief   Finds the point on the screen.
;
; @details The place must be in front of the eye.
;
; @param   xmm0  units to the right
; @param   xmm1  units to the top
; @param   xmm2  units to the front
; @retval  xmm0  X on the screen, xmm1 Y on the screen
;
To_Screen:
.To_Screen_Start:
  movss     xmm3, [Half_Width]                                  ; load the zoom
  divss     xmm3, xmm2                                          ; far things get small
  mulss     xmm0, xmm3                                          ; way to the right in pixels
  mulss     xmm1, xmm3                                          ; way to the top in pixels
  addss     xmm0, [Half_Width]                                  ; count from the left edge
  movss     xmm4, [Half_Height]                                 ; load the middle
  subss     xmm4, xmm1                                          ; the screen counts down
  movaps    xmm1, xmm4                                          ; load the second result
  ret                                                           ; return to caller

;
; @brief   Draws a line between two places.
;
; @details What lies behind the eye is cut off first.
;
; @param   rcx  address of X, Y and height of one end
; @param   rdx  address of the other end
; @param   r8d  color
; @retval  None
;
Draw_Edge:
.Draw_Edge_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  mov       rbx, rdx                                            ; keep the second end
  mov       r12d, r8d                                           ; keep the color
  movss     xmm0, [rcx]                                         ; load X
  movss     xmm1, [rcx+4]                                       ; load Y
  movss     xmm2, [rcx+8]                                       ; load the height
  call      To_Eye                                              ; see it from the eye
  movss     [From_Here], xmm0                                   ; keep the way to the right
  movss     [From_Here+4], xmm1                                 ; keep the way to the top
  movss     [From_Here+8], xmm2                                 ; keep the way to the front
  movss     xmm0, [rbx]                                         ; load X
  movss     xmm1, [rbx+4]                                       ; load Y
  movss     xmm2, [rbx+8]                                       ; load the height
  call      To_Eye                                              ; see it from the eye
  movss     [To_There], xmm0                                    ; keep the way to the right
  movss     [To_There+4], xmm1                                  ; keep the way to the top
  movss     [To_There+8], xmm2                                  ; keep the way to the front
  lea       rcx, [From_Here]                                    ; cut this end
  lea       rdx, [To_There]                                     ; on the way to the other one
  call      Cut_Near                                            ; is something in front?
  test      eax, eax                                            ; is the answer no?
  jz        .Draw_Edge_Pop_Registers                            ; branch if all is behind us
  lea       rcx, [To_There]                                     ; cut the other end
  lea       rdx, [From_Here]                                    ; on the way to this one
  call      Cut_Near                                            ; it must be in front now
.Draw_Edge_Screen:
  movss     xmm0, [To_There]                                    ; load the way to the right
  movss     xmm1, [To_There+4]                                  ; load the way to the top
  movss     xmm2, [To_There+8]                                  ; load the way to the front
  call      To_Screen                                           ; find the point
  cvtss2si  r8d, xmm0                                           ; X of the second end
  cvtss2si  r9d, xmm1                                           ; Y of the second end
  movss     xmm0, [From_Here]                                   ; load the way to the right
  movss     xmm1, [From_Here+4]                                 ; load the way to the top
  movss     xmm2, [From_Here+8]                                 ; load the way to the front
  call      To_Screen                                           ; find the point
  cvtss2si  ecx, xmm0                                           ; X of the first end
  cvtss2si  edx, xmm1                                           ; Y of the first end
  mov       [rsp+32], r12d                                      ; the color is place 5
  call      DrawLine                                            ; draw the line
.Draw_Edge_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves an end that is too near to the eye.
;
; @details It goes along the edge until it is far enough.
;
; @param   rcx  address of the end
; @param   rdx  address of the other end
; @retval  eax  0 if both ends are too near
;
Cut_Near:
.Cut_Near_Compare:
  mov       eax, 1                                              ; expect that all is well
  movss     xmm0, [Near_End]                                    ; load the near end
  subss     xmm0, [rcx+8]                                       ; how much is missing?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is something missing?
  jbe       .Cut_Near_Done                                      ; branch if not
  movss     xmm2, [rdx+8]                                       ; depth of the other end
  comiss    xmm2, [Near_End]                                    ; is it far enough?
  jbe       .Cut_Near_Behind                                    ; branch if not
  subss     xmm2, [rcx+8]                                       ; length of the whole way
  divss     xmm0, xmm2                                          ; which part must be cut?
.Cut_Near_Move:
  movss     xmm1, [rdx]                                         ; right, other end
  subss     xmm1, [rcx]                                         ; the way there
  mulss     xmm1, xmm0                                          ; only this part
  addss     xmm1, [rcx]                                         ; from here
  movss     [rcx], xmm1                                         ; store the new way to the right
  movss     xmm1, [rdx+4]                                       ; top, other end
  subss     xmm1, [rcx+4]                                       ; the way there
  mulss     xmm1, xmm0                                          ; only this part
  addss     xmm1, [rcx+4]                                       ; from here
  movss     [rcx+4], xmm1                                       ; store the new way to the top
  movss     xmm1, [Near_End]                                    ; load the near end
  movss     [rcx+8], xmm1                                       ; store the new depth
  ret                                                           ; return to caller
.Cut_Near_Behind:
  xor       eax, eax                                            ; nothing to see
.Cut_Near_Done:
  ret                                                           ; return to caller

;
; @brief   Fills one row of the table.
;
; @details The row does the same as one dot product in To_Eye.
;
; @param   rcx  address of the arrow
; @param   rdx  address of the first number
; @retval  None
;
Fill_Row:
.Fill_Row_Start:
  movss     xmm0, [rcx]                                         ; load X of the arrow
  movss     [rdx], xmm0                                         ; store it in column 1
  mulss     xmm0, [Eye]                                         ; times X of the eye
  movss     xmm1, [rcx+4]                                       ; load Y of the arrow
  movss     [rdx+16], xmm1                                      ; store it in column 2
  mulss     xmm1, [Eye+4]                                       ; times Y of the eye
  addss     xmm0, xmm1                                          ; add both
  movss     xmm1, [rcx+8]                                       ; load the height of the arrow
  movss     [rdx+32], xmm1                                      ; store it in column 3
  mulss     xmm1, [Eye+8]                                       ; times the height of the eye
  addss     xmm0, xmm1                                          ; add all three
  xorps     xmm0, [Flip_Sign]                                   ; turn the sign
  movss     [rdx+48], xmm0                                      ; store it in column 4
  ret                                                           ; return to caller

;
; @brief   Fills all four rows of the table.
;
; @details Row 3 says what hides what, row 4 divides the others.
;
; @param   None
; @retval  None
;
Fill_Table:
.Fill_Table_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm2, [Shape_Of_Window]                             ; the window is wider than high
  movss     xmm0, [To_Top]                                      ; load X of the arrow
  mulss     xmm0, xmm2                                          ; fit it to the window
  movss     [Tall], xmm0                                        ; store it
  movss     xmm0, [To_Top+4]                                    ; load Y of the arrow
  mulss     xmm0, xmm2                                          ; fit it to the window
  movss     [Tall+4], xmm0                                      ; store it
  movss     xmm0, [To_Top+8]                                    ; load the height of the arrow
  mulss     xmm0, xmm2                                          ; fit it to the window
  movss     [Tall+8], xmm0                                      ; store it
  lea       rcx, [To_Right]                                     ; row 1 goes to the right
  lea       rdx, [Table]                                        ; load its address
  call      Fill_Row                                            ; fill it
  lea       rcx, [Tall]                                         ; row 2 goes to the top
  lea       rdx, [Table+4]                                      ; load its address
  call      Fill_Row                                            ; fill it
  lea       rcx, [To_Front]                                     ; row 3 goes to the front
  lea       rdx, [Table+8]                                      ; load its address
  call      Fill_Row                                            ; fill it
  movss     xmm0, [Table+56]                                    ; load the last number of row 3
  subss     xmm0, [Twice_Near]                                  ; the near end gets -1
  movss     [Table+56], xmm0                                    ; store it
  lea       rcx, [To_Front]                                     ; row 4 is the depth itself
  lea       rdx, [Table+12]                                     ; load its address
  call      Fill_Row                                            ; fill it
.Fill_Table_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Lets the card draw the view.
;
; @details From now on, corners are places on the map.
;
; @param   None
; @retval  None
;
Start_View:
.Start_View_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Fill_Table                                          ; calculate the table
  call      rlDrawRenderBatchActive                             ; finish what was drawn before
  mov       ecx, 0x1701                                         ; number of the projection table
  call      rlMatrixMode                                        ; choose it
  call      rlPushMatrix                                        ; keep the old one
  call      rlLoadIdentity                                      ; empty it
  lea       rcx, [Table]                                        ; load address of our table
  call      rlMultMatrixf                                       ; give it to raylib
  mov       ecx, 0x1700                                         ; number of the second table
  call      rlMatrixMode                                        ; choose it
  call      rlLoadIdentity                                      ; it changes nothing
  call      rlEnableDepthTest                                   ; near things hide far ones
  call      rlDisableBackfaceCulling                            ; draw both sides of each shape
.Start_View_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Goes back to flat drawing.
;
; @details From now on, corners are pixels again.
;
; @param   None
; @retval  None
;
Stop_View:
.Stop_View_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      rlDrawRenderBatchActive                             ; draw all shapes
  mov       ecx, 0x1701                                         ; number of the projection table
  call      rlMatrixMode                                        ; choose it
  call      rlPopMatrix                                         ; bring the old one back
  mov       ecx, 0x1700                                         ; number of the second table
  call      rlMatrixMode                                        ; choose it
  call      rlLoadIdentity                                      ; it changes nothing
  call      rlDisableDepthTest                                  ; draw over everything again
  call      rlEnableBackfaceCulling                             ; as it was before
.Stop_View_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller
