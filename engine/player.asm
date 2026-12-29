;
; FILE: player.asm
;
; DESCRIPTION:
; Reads keys and mouse, and moves the player.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Cosine                                                   ; calculates the cosine of an angle
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern Eye_Tilt                                                 ; how far the player looks up
extern GetMouseDelta                                            ; gives the way of the mouse
extern IsKeyDown                                                ; asks if a key is held down
extern Length                                                   ; measures the length of an arrow
extern Place_List                                               ; all things that the map asks for
extern Set_View                                                 ; finds the three arrows of the eye
extern Sine                                                     ; calculates the sine of an angle
extern Step                                                     ; seconds since the last picture

global Player                                                   ; the player as a body
global Move_X                                                   ; way to go in this picture, X
global Move_Y                                                   ; way to go in this picture, Y
global Read_Axis                                                ; turns two keys into a direction
global Turn_Player                                              ; turns the player
global Walk_Player                                              ; finds the way of the player
global Set_Eye                                                  ; puts the eye above the player
global Place_Player                                             ; puts the player on the start

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_DOWN                      equ 264                           ; number of the key
KEY_UP                        equ 265                           ; number of the key
CALM_PICTURES                 equ 10                            ; pictures at the start without mouse

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Turn_Speed:
  dd        140.0                                               ; degrees in one second
Mouse_Speed:
  dd        0.15                                                ; degrees for one step of the mouse
Tilt_Limit:
  dd        60.0                                                ; the head goes no further
Walk_Speed:
  dd        260.0                                               ; units in one second
Eye_Height:
  dd        41.0                                                ; from the feet to the eyes
Climb_Speed:
  dd        160.0                                               ; how fast the eyes follow a step
Player:
  dd        0.0, 0.0, 0.0, 0.0                                  ; X, Y, height of the feet, angle
  dd        16.0, 56.0, 0.0, 0                                  ; radius, height, falling, empty

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Move_X:
  resd      1                                                   ; units
Move_Y:
  resd      1                                                   ; units
To_Front_Now:
  resd      1                                                   ; -1, 0 or 1
To_Side_Now:
  resd      1                                                   ; -1, 0 or 1
Now_Sine:
  resd      1                                                   ; sine of the angle
Now_Cosine:
  resd      1                                                   ; cosine of the angle
Mouse:
  resd      2                                                   ; way of the mouse, across and down
Pictures:
  resd      1                                                   ; pictures since the start

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns two keys into a direction.
;
; @details If both are held, they cancel each other.
;
; @param   ecx  key for back
; @param   edx  key for forward
; @retval  xmm0  -1, 0 or 1
;
Read_Axis:
.Read_Axis_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, edx                                            ; keep the second key
  call      IsKeyDown                                           ; is the first key down?
  movzx     r12d, al                                            ; keep the answer, 0 or 1
  mov       ecx, ebx                                            ; load the second key
  call      IsKeyDown                                           ; is it down?
  movzx     eax, al                                             ; make it a dword
  sub       eax, r12d                                           ; forward minus back
  cvtsi2ss  xmm0, eax                                           ; make it a float
.Read_Axis_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Turns the player.
;
; @details Angles grow to the left, so right is minus.
;
; @param   None
; @retval  None
;
Turn_Player:
.Turn_Player_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      GetMouseDelta                                       ; two floats in one register
  mov       [Mouse], rax                                        ; Windows returns them in rax
  xor       eax, eax                                            ; load no way
  cmp       dword [Pictures], CALM_PICTURES                     ; is this one of the first pictures?
  jae       .Turn_Player_Keys                                   ; no, the mouse counts
  mov       [Mouse], rax                                        ; the mouse jumps when the window catches it
  inc       dword [Pictures]                                    ; count the picture
.Turn_Player_Keys:
  mov       ecx, KEY_RIGHT                                      ; this one makes the angle smaller
  mov       edx, KEY_LEFT                                       ; this one makes it larger
  call      Read_Axis                                           ; read both
  mulss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Mouse]                                       ; load the way across
  mulss     xmm1, [Mouse_Speed]                                 ; as degrees
  subss     xmm0, xmm1                                          ; to the right is minus
  addss     xmm0, [Player+Body.angle]                           ; add the old angle
  movss     [Player+Body.angle], xmm0                           ; store the new one
  mov       ecx, KEY_DOWN                                       ; this one looks down
  mov       edx, KEY_UP                                         ; this one looks up
  call      Read_Axis                                           ; read both
  mulss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Mouse+4]                                     ; load the way down
  mulss     xmm1, [Mouse_Speed]                                 ; as degrees
  subss     xmm0, xmm1                                          ; down is minus
  addss     xmm0, [Eye_Tilt]                                    ; add the old tilt
  minss     xmm0, [Tilt_Limit]                                  ; not too far up
  xorps     xmm1, xmm1                                          ; load 0
  subss     xmm1, [Tilt_Limit]                                  ; the same limit below zero
  maxss     xmm0, xmm1                                          ; not too far down
  movss     [Eye_Tilt], xmm0                                    ; store the new one
.Turn_Player_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Finds the way of the player.
;
; @details The result is in Move_X and Move_Y. Nothing moves yet.
;
; @param   None
; @retval  None
;
Walk_Player:
.Walk_Player_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 'S'                                            ; this key goes back
  mov       edx, 'W'                                            ; this key goes forward
  call      Read_Axis                                           ; read both
  movss     [To_Front_Now], xmm0                                ; keep it
  mov       ecx, 'A'                                            ; this key goes left
  mov       edx, 'D'                                            ; this key goes right
  call      Read_Axis                                           ; read both
  movss     [To_Side_Now], xmm0                                 ; keep it
  movss     xmm0, [Player+Body.angle]                           ; load the angle
  call      Sine                                                ; its sine
  movss     [Now_Sine], xmm0                                    ; keep it
  movss     xmm0, [Player+Body.angle]                           ; load the angle
  call      Cosine                                              ; its cosine
  movss     [Now_Cosine], xmm0                                  ; keep it
.Walk_Player_Arrow:
  mulss     xmm0, [To_Front_Now]                                ; forward goes along the cosine
  movss     xmm1, [Now_Sine]                                    ; load the sine
  mulss     xmm1, [To_Side_Now]                                 ; right goes along the sine
  addss     xmm0, xmm1                                          ; X of the way
  movss     [Move_X], xmm0                                      ; store it
  movss     xmm1, [Now_Sine]                                    ; load the sine
  mulss     xmm1, [To_Front_Now]                                ; forward goes along the sine
  movss     xmm2, [Now_Cosine]                                  ; load the cosine
  mulss     xmm2, [To_Side_Now]                                 ; right goes against the cosine
  subss     xmm1, xmm2                                          ; Y of the way
  movss     [Move_Y], xmm1                                      ; store it
  call      Length                                              ; how long is this arrow?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is there a way at all?
  jbe       .Walk_Player_Pop_Registers                          ; branch if not
  movss     xmm1, [Walk_Speed]                                  ; units in one second
  mulss     xmm1, [Step]                                        ; units in this picture
  divss     xmm1, xmm0                                          ; divided by the length
  movss     xmm0, [Move_X]                                      ; load X
  mulss     xmm0, xmm1                                          ; the right length now
  movss     [Move_X], xmm0                                      ; store it
  movss     xmm0, [Move_Y]                                      ; load Y
  mulss     xmm0, xmm1                                          ; the right length now
  movss     [Move_Y], xmm0                                      ; store it
.Walk_Player_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Puts the eye above the player.
;
; @details It climbs softly, so stairs don't shake the picture.
;
; @param   None
; @retval  None
;
Set_Eye:
.Set_Eye_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rax, [Player+Body.x]                                ; load X and Y at once
  mov       [Eye], rax                                          ; the eye is above the feet
  mov       eax, [Player+Body.angle]                            ; load the angle
  mov       [Eye_Angle], eax                                    ; the eye looks the same way
  movss     xmm0, [Player+Body.z]                               ; load the height of the feet
  addss     xmm0, [Eye_Height]                                  ; here the eye wants to be
  movss     xmm1, [Climb_Speed]                                 ; units in one second
  mulss     xmm1, [Step]                                        ; units in this picture
  addss     xmm1, [Eye+8]                                       ; the highest place for now
  minss     xmm0, xmm1                                          ; not faster than that
  movss     [Eye+8], xmm0                                       ; store the height
  call      Set_View                                            ; make the three arrows
.Set_Eye_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Puts the player on the start.
;
; @details It is the thing with number 1.
;
; @param   None
; @retval  eax  1 if there is a start, else 0
;
Place_Player:
.Place_Player_Start:
  mov       r10, [Place_List+List.items]                        ; begin with the first thing
  mov       r11d, [Place_List+List.count]                       ; load the number of things
.Place_Player_Next:
  test      r11d, r11d                                          ; are there more?
  jz        .Place_Player_None                                  ; branch if not
  cmp       dword [r10+Place.type], 1                           ; is it the start?
  je        .Place_Player_Found                                 ; branch if it is
  add       r10, Place_size                                     ; go to the next thing
  dec       r11d                                                ; one less to look at
  jmp       .Place_Player_Next                                  ; repeat
.Place_Player_Found:
  mov       rax, [r10+Place.x]                                  ; load X and Y at once
  mov       [Player+Body.x], rax                                ; store both
  mov       eax, [r10+Place.angle]                              ; load the angle
  mov       [Player+Body.angle], eax                            ; store it
  mov       dword [Eye_Tilt], 0                                 ; look straight ahead
  mov       eax, 1                                              ; it worked
  ret                                                           ; return to caller
.Place_Player_None:
  xor       eax, eax                                            ; the map has no start
  ret                                                           ; return to caller
