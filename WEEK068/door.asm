;
; FILE: door.asm
;
; DESCRIPTION:
; Solution: a door that opens, waits and closes.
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
extern GetFrameTime                                             ; gives the time of one picture
extern InitWindow                                               ; opens a window
extern IsKeyPressed                                             ; asks if a key was just pressed
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GOLD                          equ 0xFF32BEFA                    ; warm yellow
GRAY                          equ 0xFF5A5446                    ; dark gray
SPACE                         equ 32                            ; number of the key

CLOSED                        equ 0                             ; the door is closed
OPENING                       equ 1                             ; it moves up
OPEN                          equ 2                             ; it waits
CLOSING                       equ 3                             ; it moves down

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Door", 0                                           ; title of the window
State:
  dd        CLOSED                                              ; what the door is doing
Opening:
  dd        0.0                                                 ; how far it is open
Highest:
  dd        140.0                                               ; pixels when it is open
Speed:
  dd        200.0                                               ; pixels per second
Timer:
  dd        0.0                                                 ; seconds until it closes
Stay:
  dd        1.0                                                 ; seconds that it stays open

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Does what the state says.
;
; @details Each state knows when the next one begins.
;
; @param   None
; @retval  None
;
Move_Door:
.Move_Door_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      GetFrameTime                                        ; seconds since the last picture
  movss     xmm1, [Speed]                                       ; load the speed
  mulss     xmm1, xmm0                                          ; the way in this picture
  movss     xmm2, [Opening]                                     ; load how far it is open
  cmp       dword [State], OPENING                              ; is it opening?
  je        .Move_Door_Opening                                  ; yes, go there
  cmp       dword [State], OPEN                                 ; is it open?
  je        .Move_Door_Open                                     ; yes, go there
  cmp       dword [State], CLOSING                              ; is it closing?
  je        .Move_Door_Closing                                  ; yes, go there
  jmp       .Move_Door_Pop_Registers                            ; it is closed
.Move_Door_Opening:
  addss     xmm2, xmm1                                          ; a little more open
  movss     [Opening], xmm2                                     ; keep it
  ucomiss   xmm2, [Highest]                                     ; is it completely open?
  jb        .Move_Door_Pop_Registers                            ; no, go on
  mov       dword [State], OPEN                                 ; now it waits
  movss     xmm0, [Stay]                                        ; load the time
  movss     [Timer], xmm0                                       ; start the timer
  jmp       .Move_Door_Pop_Registers                            ; done
.Move_Door_Open:
  movss     xmm1, [Timer]                                       ; load the timer
  subss     xmm1, xmm0                                          ; the time goes by
  movss     [Timer], xmm1                                       ; keep it
  xorps     xmm0, xmm0                                          ; load 0
  ucomiss   xmm1, xmm0                                          ; is it over?
  ja        .Move_Door_Pop_Registers                            ; no, wait
  mov       dword [State], CLOSING                              ; now it closes
  jmp       .Move_Door_Pop_Registers                            ; done
.Move_Door_Closing:
  subss     xmm2, xmm1                                          ; a little less open
  xorps     xmm0, xmm0                                          ; load 0
  maxss     xmm2, xmm0                                          ; not below 0
  movss     [Opening], xmm2                                     ; keep it
  ucomiss   xmm2, xmm0                                          ; is it completely closed?
  ja        .Move_Door_Pop_Registers                            ; no, go on
  mov       dword [State], CLOSED                               ; now it is closed
.Move_Door_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Space opens the door.
;
; @details The state says what the door is doing now.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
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
  mov       ecx, SPACE                                          ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Move                                          ; yes, only move
  cmp       dword [State], CLOSED                               ; is the door closed?
  jne       .main_Move                                          ; no, it moves already
  mov       dword [State], OPENING                              ; open it
.main_Move:
  call      Move_Door                                           ; one step
  mov       ecx, 200                                            ; left edge
  mov       edx, 120                                            ; top edge
  mov       r8d, 240                                            ; width
  mov       r9d, 200                                            ; height
  mov       dword [rsp+32], GRAY                                ; color
  call      DrawRectangle                                       ; draw the wall
  mov       ecx, 270                                            ; left edge
  mov       edx, 180                                            ; top edge
  mov       r8d, 100                                            ; width
  mov       r9d, 140                                            ; height
  mov       dword [rsp+32], NIGHT                               ; color
  call      DrawRectangle                                       ; draw the hole
  cvttss2si eax, [Opening]                                      ; how far is it open?
  mov       ecx, 270                                            ; load the left edge
  mov       edx, 180                                            ; load the top edge
  mov       r8d, 100                                            ; load the width
  mov       r9d, 140                                            ; height of a closed door
  sub       r9d, eax                                            ; the lower part is open
  mov       dword [rsp+32], GOLD                                ; load the color
  call      DrawRectangle                                       ; draw the door
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
