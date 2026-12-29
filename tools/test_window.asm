;
; FILE: test_window.asm
;
; DESCRIPTION:
; Test window for the programs of the book.
; The linker puts these functions in front of raylib. The window
; stays hidden, the time is always the same, and the keys come
; from the numbers that are typed in: the last picture, and then
; for each key its number, its first and its last picture.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern scanf                                                    ; reads numbers
extern SetTraceLogLevel                                         ; says what raylib writes
extern SetConfigFlags                                           ; sets options of the window
extern SetRandomSeed                                            ; begins the row of chance
extern rlDrawRenderBatchActive                                  ; draws what is still waiting
extern getenv                                                   ; reads a variable of the system
extern TakeScreenshot                                           ; writes the picture into a file
extern __real_InitWindow                                        ; opens a window
extern __real_EndDrawing                                        ; shows the finished picture

global __wrap_InitWindow                                        ; takes the place of InitWindow
global __wrap_WindowShouldClose                                 ; the same for the end
global __wrap_EndDrawing                                        ; the same for the picture
global __wrap_IsKeyDown                                         ; the same for held keys
global __wrap_IsKeyPressed                                      ; the same for new keys
global __wrap_GetFrameTime                                      ; the same for the time
global __wrap_GetTime                                           ; the same for the clock
global __wrap_SetTargetFPS                                      ; the same for the speed
global __wrap_GetMouseDelta                                     ; the same for the mouse
global __wrap_IsMouseButtonDown                                 ; the same for its buttons
global __wrap_DisableCursor                                     ; the same for its arrow
global __wrap_InitAudioDevice                                   ; tests make no noise
global __wrap_LoadSoundFromWave                                 ; so there are no sounds
global __wrap_PlaySound                                         ; and nothing to play

QUIET                         equ 4                             ; only warnings and faults
HIDDEN                        equ 0x80                          ; the window stays hidden
MOST                          equ 3000                          ; how many numbers may be typed

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%d", 0                                             ; one number
Name_Picture:
  db        "TEST_PICTURE", 0                                   ; variable that names the picture
  align     8                                                   ; begin at a multiple of 8
Rate:
  dq        60.0                                                ; pictures per second
Step:
  dd        0.016666668                                         ; time of one picture in seconds
Number:
  dd        1                                                   ; number of the current picture
Typed:
  dd        1                                                   ; number of the last picture
  times     MOST dd 0                                           ; key, first picture, last picture

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads what is typed and opens a hidden window.
;
; @details Chance always begins at the same place.
;
; @param   ecx  width
; @param   edx  height
; @param   r8  title
; @retval  None
;
__wrap_InitWindow:
.__wrap_InitWindow_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the width
  mov       r12d, edx                                           ; keep the height
  mov       r13, r8                                             ; keep the title
  call      Read_Typed                                          ; read all numbers
  mov       ecx, QUIET                                          ; load the level
  call      SetTraceLogLevel                                    ; write only warnings
  mov       ecx, HIDDEN                                         ; load the option
  call      SetConfigFlags                                      ; hide the window
  mov       ecx, ebx                                            ; load the width
  mov       edx, r12d                                           ; load the height
  mov       r8, r13                                             ; load the title
  call      __real_InitWindow                                   ; open the window
  mov       ecx, 1                                              ; load the seed
  call      SetRandomSeed                                       ; begin the row of chance
.__wrap_InitWindow_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Reads numbers until there are no more.
;
; @details Without numbers the first picture is the last one.
;
; @param   None
; @retval  None
;
Read_Typed:
.Read_Typed_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Typed]                                        ; begin with the first place
.Read_Typed_Next:
  lea       rcx, [Form]                                         ; load address of the form
  mov       rdx, rbx                                            ; load address of the place
  call      scanf                                               ; read one number
  add       rbx, 4                                              ; go to the next place
  cmp       eax, 1                                              ; was there a number?
  je        .Read_Typed_Next                                    ; yes, go on
.Read_Typed_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks if the last picture was shown.
;
; @details It is always the same number, so each test is the same.
;
; @param   None
; @retval  eax  1 if the program should end
;
__wrap_WindowShouldClose:
.__wrap_WindowShouldClose_Compare:
  xor       eax, eax                                            ; expect no
  mov       r10d, [Number]                                      ; load the number of the picture
  cmp       r10d, [Typed]                                       ; compare with the last one
  setg      al                                                  ; 1 if it was shown
  ret                                                           ; return to caller

;
; @brief   Ends a picture and keeps the last one in a file.
;
; @details The number of the picture goes up.
;
; @param   None
; @retval  None
;
__wrap_EndDrawing:
.__wrap_EndDrawing_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, [Number]                                       ; load the number of the picture
  inc       dword [Number]                                      ; go to the next one
  cmp       eax, [Typed]                                        ; is this the last one?
  jne       .__wrap_EndDrawing_Show                             ; no, only show it
  call      rlDrawRenderBatchActive                             ; draw what is still waiting
  lea       rcx, [Name_Picture]                                 ; load address of the name
  call      getenv                                              ; where should the picture go?
  mov       rcx, rax                                            ; load the path
  call      TakeScreenshot                                      ; write the picture
.__wrap_EndDrawing_Show:
  call      __real_EndDrawing                                   ; show the picture
.__wrap_EndDrawing_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Asks if a key is held down in this picture.
;
; @details The key is down from its first to its last picture.
;
; @param   ecx  number of the key
; @retval  eax  1 if it is down
;
__wrap_IsKeyDown:
.__wrap_IsKeyDown_Start:
  lea       r10, [Typed+4]                                      ; begin with the first key
  mov       r11d, [Number]                                      ; load the number of the picture
.__wrap_IsKeyDown_Next:
  mov       eax, [r10]                                          ; load one key
  cmp       eax, 0                                              ; is this the end?
  je        .__wrap_IsKeyDown_Done                              ; yes, it is not down
  add       r10, 12                                             ; go to the next key
  cmp       eax, ecx                                            ; is it this key?
  jne       .__wrap_IsKeyDown_Next                              ; no, go on
  cmp       r11d, [r10-8]                                       ; compare with the first picture
  jl        .__wrap_IsKeyDown_Next                              ; it comes later
  cmp       r11d, [r10-4]                                       ; compare with the last picture
  jg        .__wrap_IsKeyDown_Next                              ; it is over
  mov       eax, 1                                              ; yes, it is down
.__wrap_IsKeyDown_Done:
  ret                                                           ; return to caller

;
; @brief   Asks if a key was pressed in this picture.
;
; @details Only the first picture of a key counts.
;
; @param   ecx  number of the key
; @retval  eax  1 if it was pressed
;
__wrap_IsKeyPressed:
.__wrap_IsKeyPressed_Start:
  lea       r10, [Typed+4]                                      ; begin with the first key
  mov       r11d, [Number]                                      ; load the number of the picture
.__wrap_IsKeyPressed_Next:
  mov       eax, [r10]                                          ; load one key
  cmp       eax, 0                                              ; is this the end?
  je        .__wrap_IsKeyPressed_Done                           ; yes, it was not pressed
  add       r10, 12                                             ; go to the next key
  cmp       eax, ecx                                            ; is it this key?
  jne       .__wrap_IsKeyPressed_Next                           ; no, go on
  cmp       r11d, [r10-8]                                       ; compare with the first picture
  jne       .__wrap_IsKeyPressed_Next                           ; it is another one
  mov       eax, 1                                              ; yes, it was pressed
.__wrap_IsKeyPressed_Done:
  ret                                                           ; return to caller

;
; @brief   Gives the time of one picture.
;
; @details It is always one sixtieth of a second.
;
; @param   None
; @retval  xmm0  seconds
;
__wrap_GetFrameTime:
.__wrap_GetFrameTime_Load:
  movss     xmm0, [Step]                                        ; load the time
  ret                                                           ; return to caller

;
; @brief   Gives the time since the start.
;
; @details It is counted in pictures.
;
; @param   None
; @retval  xmm0  seconds, 64 bits
;
__wrap_GetTime:
.__wrap_GetTime_Calculate:
  cvtsi2sd  xmm0, dword [Number]                                ; load the number of the picture
  divsd     xmm0, [Rate]                                        ; divide by the pictures per second
  ret                                                           ; return to caller

;
; @brief   Does nothing, so that the test runs fast.
;
; @details The time doesn't come from the clock.
;
; @param   ecx  pictures per second
; @retval  None
;
__wrap_SetTargetFPS:
.__wrap_SetTargetFPS_Done:
  ret                                                           ; return to caller

;
; @brief   Says that the mouse never moves.
;
; @details Two floats, both are 0.
;
; @param   None
; @retval  0 and 0
;
__wrap_GetMouseDelta:
.__wrap_GetMouseDelta_Done:
  xor       eax, eax                                            ; Windows wants them in rax
  ret                                                           ; return to caller

;
; @brief   Says that no button is down.
;
; @details The tests use keys.
;
; @param   None
; @retval  eax  0
;
__wrap_IsMouseButtonDown:
.__wrap_IsMouseButtonDown_Done:
  xor       eax, eax                                            ; the answer is no
  ret                                                           ; return to caller

;
; @brief   Leaves the arrow of the mouse alone.
;
; @details Somebody may be working at this computer.
;
; @param   None
; @retval  None
;
__wrap_DisableCursor:
.__wrap_DisableCursor_Done:
  ret                                                           ; return to caller

;
; @brief   Leaves the sound card alone.
;
; @details Tests are quiet.
;
; @param   None
; @retval  None
;
__wrap_InitAudioDevice:
.__wrap_InitAudioDevice_Done:
  ret                                                           ; return to caller

;
; @brief   Loads no sound.
;
; @details The table of the caller stays empty.
;
; @param   None
; @retval  None
;
__wrap_LoadSoundFromWave:
.__wrap_LoadSoundFromWave_Done:
  ret                                                           ; return to caller

;
; @brief   Plays nothing.
;
; @details Tests are quiet.
;
; @param   None
; @retval  None
;
__wrap_PlaySound:
.__wrap_PlaySound_Done:
  ret                                                           ; return to caller
