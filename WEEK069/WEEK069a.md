# Week 69a: Every Line and Every Step in GDB

This is the second notebook of [Week 69](WEEK069.md), *Project: A 2D Game, the Map and the Walls*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `clock.asm`: the source code

```nasm
;
; FILE: clock.asm
;
; DESCRIPTION:
; Solution: Data Run with a time limit.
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
extern DrawText                                                 ; draws text
extern EndDrawing                                               ; shows the finished picture
extern GetFrameTime                                             ; gives the time of one picture
extern InitWindow                                               ; opens a window
extern IsKeyDown                                                ; asks if a key is held down
extern IsKeyPressed                                             ; asks if a key was just pressed
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
RED                           equ 0xFF3C28E6                    ; warning red
GOLD                          equ 0xFF32BEFA                    ; warm yellow
WHITE                         equ 0xFFEEF0EB                    ; nearly white
GRAY                          equ 0xFF5A5446                    ; dark gray
DARK                          equ 0xFF2D2A23                    ; nearly invisible
LEFT                          equ 263                           ; number of the key
RIGHT                         equ 262                           ; number of the key
UP                            equ 265                           ; number of the key
DOWN                          equ 264                           ; number of the key
SPACE                         equ 32                            ; number of the key
TILE                          equ 32                            ; pixels of one tile
COLUMNS                       equ 20                            ; tiles in one row
ROWS                          equ 11                            ; rows of the map
TOP                           equ 48                            ; pixels above the map
SIZE                          equ 22                            ; pixels of player and guards
MARGIN                        equ 5                             ; free pixels around them in a tile

TITLE                         equ 0                             ; the game waits for the start
PLAY                          equ 1                             ; the game runs
WON                           equ 2                             ; the player has won
LOST                          equ 3                             ; the player has lost
MOST                          equ 8                             ; places for guards

struc Look                                                      ; how a letter of the map looks
.letter:
  resd      1                                                   ; the letter
.gap:
  resd      1                                                   ; free pixels at each side
.color:
  resd      1                                                   ; color
endstruc

struc Guard                                                     ; one guard
.place:
  resd      2                                                   ; column and row
.axis:
  resd      1                                                   ; 0 to the side, 1 up and down
.way:
  resd      1                                                   ; 1.0 forward, -1.0 back
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Data Run", 0                                       ; title of the window
Level:
  db        "####################"                              ; row 0
  db        "#P..#....o...#....o#"                              ; row 1
  db        "#.#.#.####.#.#.##.##"                              ; row 2
  db        "#.#...#o...#...#...#"                              ; row 3
  db        "#.#####.##.#####.#.#"                              ; row 4
  db        "#...h.........h..#o#"                              ; row 5
  db        "#.###.####.###.##..#"                              ; row 6
  db        "#o#...#...v#...#...#"                              ; row 7
  db        "###.#.#.##.#.#.#.#.#"                              ; row 8
  db        "#...#o..#o...#...#E#"                              ; row 9
  db        "####################"                              ; row 10
Looks:
  dd        '#', 1, GRAY                                        ; wall
  dd        'o', 12, GOLD                                       ; chip with data
  dd        'E', 4, DARK                                        ; exit, closed
  dd        'O', 4, WHITE                                       ; exit, open
Looks_End:
Messages:
  dq        Text_Title, 0, Text_Won, Text_Lost                  ; one text per state
Text_Title:
  db        "DATA RUN - PRESS SPACE", 0                         ; before the game
Text_Won:
  db        "YOU GOT IT ALL", 0                                 ; after a win
Text_Lost:
  db        "THEY CAUGHT YOU", 0                                ; after the last life
Speed:
  dd        120.0                                               ; the player, pixels per second
Time_Most:
  dd        0.05                                                ; longest time of one picture
Guard_Speed:
  dd        90.0                                                ; the guards, pixels per second
Touch:
  dd        400.0                                               ; 20 pixels, as a square
State:
  dd        TITLE                                               ; what the game is doing
Limit:
  dd        60.0                                                ; seconds for the whole level
Pixels:
  dd        10.0                                                ; pixels of the bar for each second

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Map:
  resb      COLUMNS*ROWS                                        ; the level while it is played
Digits:
  resb      8                                                   ; text of the points, and the 0
  alignb    8                                                   ; begin at a multiple of 8
Exit:
  resq      1                                                   ; address of the exit in the map
Player:
  resd      2                                                   ; column and row
Start:
  resd      2                                                   ; where the player begins
Guards:
  resb      MOST*Guard_size                                     ; all guards
Guard_Count:
  resd      1                                                   ; how many guards there are
Score:
  resd      1                                                   ; the points
Lives:
  resd      1                                                   ; how many lives are left
Chips:
  resd      1                                                   ; how many chips are left
Time:
  resd      1                                                   ; seconds since the last picture
Step:
  resd      1                                                   ; the way that somebody tries to go
Rest:
  resd      1                                                   ; seconds that are left

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Begins a new game.
;
; @details The level is copied, so the original stays as it is.
;
; @param   None
; @retval  None
;
Start_Game:
.Start_Game_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       dword [Score], 0                                    ; no points yet
  mov       dword [Lives], 3                                    ; three lives
  mov       dword [Chips], 0                                    ; they are counted now
  mov       dword [Guard_Count], 0                              ; no guard yet
  mov       dword [State], PLAY                                 ; the game runs
  movss     xmm0, [Limit]                                       ; load the full time
  movss     [Rest], xmm0                                        ; it begins to run
  xor       ebx, ebx                                            ; begin with letter 0
.Start_Game_Next:
  lea       r10, [Level]                                        ; load address of the level
  mov       ecx, ebx                                            ; load the number of the tile
  movzx     edx, byte [r10+rbx]                                 ; load the letter
  call      Put_Letter                                          ; put it into the map
  inc       ebx                                                 ; go to the next one
  cmp       ebx, COLUMNS*ROWS                                   ; compare with the count
  jl        .Start_Game_Next                                    ; repeat for all
.Start_Game_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts one letter of the level into the map.
;
; @details The player and the guards become things that can move.
;
; @param   ecx  number of the tile
; @param   edx  the letter
; @retval  None
;
Put_Letter:
.Put_Letter_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r10d, ecx                                           ; keep the number
  mov       r11d, edx                                           ; keep the letter
  lea       rbx, [Map]                                          ; load address of the map
  add       rbx, r10                                            ; address of the tile
  mov       byte [rbx], '.'                                     ; expect an empty tile
  mov       eax, r10d                                           ; load the number
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, COLUMNS                                        ; load the tiles of a row
  div       ecx                                                 ; eax is the row, edx the column
  imul      edx, edx, TILE                                      ; column in pixels
  add       edx, MARGIN                                         ; in the middle of the tile
  cvtsi2ss  xmm0, edx                                           ; make it a float
  imul      eax, eax, TILE                                      ; row in pixels
  add       eax, MARGIN                                         ; in the middle of the tile
  cvtsi2ss  xmm1, eax                                           ; make it a float
  cmp       r11d, 'P'                                           ; is it the player?
  je        .Put_Letter_Player                                  ; yes, go there
  cmp       r11d, 'h'                                           ; a guard that walks to the side?
  je        .Put_Letter_Guard                                   ; yes, go there
  cmp       r11d, 'v'                                           ; a guard that walks up and down?
  je        .Put_Letter_Guard                                   ; yes, go there
  mov       [rbx], r11b                                         ; no, keep the letter
  cmp       r11d, 'E'                                           ; is it the exit?
  jne       .Put_Letter_Chip                                    ; no, ask the next question
  mov       [Exit], rbx                                         ; keep its address
.Put_Letter_Chip:
  cmp       r11d, 'o'                                           ; is it a chip?
  jne       .Put_Letter_Pop_Registers                           ; no, done
  inc       dword [Chips]                                       ; one more to collect
  jmp       .Put_Letter_Pop_Registers                           ; done
.Put_Letter_Player:
  movss     [Player], xmm0                                      ; the player stands here
  movss     [Player+4], xmm1                                    ; keep the row, too
  mov       rax, [Player]                                       ; load both numbers at once
  mov       [Start], rax                                        ; keep the place for later
  jmp       .Put_Letter_Pop_Registers                           ; done
.Put_Letter_Guard:
  mov       eax, [Guard_Count]                                  ; load the number of guards
  inc       dword [Guard_Count]                                 ; one more
  imul      eax, eax, Guard_size                                ; the distance in the list
  lea       rbx, [Guards]                                       ; load address of the list
  add       rbx, rax                                            ; address of the new guard
  movss     [rbx+Guard.place], xmm0                             ; store the column
  movss     [rbx+Guard.place+4], xmm1                           ; store the row
  xor       eax, eax                                            ; expect axis 0
  cmp       r11d, 'v'                                           ; does it walk up and down?
  sete      al                                                  ; then it is axis 1
  mov       [rbx+Guard.axis], eax                               ; store the axis
  mov       dword [rbx+Guard.way], __?float32?__(1.0)           ; forward
.Put_Letter_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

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
; @brief   Finds the letter at a place of the map.
;
; @details Dividing by 32 is a shift by 5 bits.
;
; @param   ecx  column in pixels
; @param   edx  row in pixels
; @retval  rax  address of the letter
;
Find_Tile:
.Find_Tile_Calculate:
  shr       ecx, 5                                              ; column in tiles
  shr       edx, 5                                              ; row in tiles
  imul      edx, edx, COLUMNS                                   ; tiles in all rows above
  add       edx, ecx                                            ; add the column
  lea       rax, [Map]                                          ; load address of the map
  add       rax, rdx                                            ; address of the letter
  ret                                                           ; return to caller

;
; @brief   Asks if a player or a guard can stand at a place.
;
; @details No corner of the box may be in a wall.
;
; @param   rcx  address of the place
; @retval  eax  1 if it is free
;
Is_Free:
.Is_Free_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  xor       r12d, r12d                                          ; begin with corner 0
.Is_Free_Next:
  cvttss2si ecx, [rbx]                                          ; load the column
  cvttss2si edx, [rbx+4]                                        ; load the row
  test      r12d, 1                                             ; is it a corner on the right?
  jz        .Is_Free_Row                                        ; no, go on
  add       ecx, SIZE-1                                         ; yes, go to the right edge
.Is_Free_Row:
  test      r12d, 2                                             ; is it a lower corner?
  jz        .Is_Free_Look                                       ; no, go on
  add       edx, SIZE-1                                         ; yes, go to the lower edge
.Is_Free_Look:
  call      Find_Tile                                           ; which letter is there?
  cmp       byte [rax], '#'                                     ; is it a wall?
  je        .Is_Free_Wall                                       ; yes, the place is not free
  inc       r12d                                                ; go to the next corner
  cmp       r12d, 4                                             ; compare with the count
  jl        .Is_Free_Next                                       ; repeat for all corners
  mov       eax, 1                                              ; all corners are free
  jmp       .Is_Free_Pop_Registers                              ; done
.Is_Free_Wall:
  xor       eax, eax                                            ; the answer is no
.Is_Free_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves along one axis, if there is room.
;
; @details If not, the old place comes back.
;
; @param   rcx  address of the place
; @param   edx  axis, 0 or 1
; @retval  eax  1 if it moved
;
Try_Move:
.Try_Move_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [rcx+rdx*4]                                    ; address of this part of the place
  mov       r12d, [rbx]                                         ; keep the old number
  movss     xmm0, [Step]                                        ; load the step
  addss     xmm0, [rbx]                                         ; add it
  movss     [rbx], xmm0                                         ; try the new place
  call      Is_Free                                             ; is there room?
  cmp       eax, 0                                              ; is the answer no?
  jne       .Try_Move_Pop_Registers                             ; there is room, stay here
  mov       [rbx], r12d                                         ; go back
.Try_Move_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves the player with the arrow keys.
;
; @details Each axis is tried alone, so one can slide along a wall.
;
; @param   None
; @retval  None
;
Move_Player:
.Move_Player_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, LEFT                                           ; load the first key
  mov       edx, RIGHT                                          ; load the second key
  call      Read_Axis                                           ; which direction?
  mulss     xmm0, [Speed]                                       ; times the speed
  mulss     xmm0, [Time]                                        ; times the time
  movss     [Step], xmm0                                        ; this is the step
  lea       rcx, [Player]                                       ; load address of the place
  mov       edx, 0                                              ; axis 0, to the side
  call      Try_Move                                            ; move, if there is room
  mov       ecx, UP                                             ; load the first key
  mov       edx, DOWN                                           ; load the second key
  call      Read_Axis                                           ; which direction?
  mulss     xmm0, [Speed]                                       ; times the speed
  mulss     xmm0, [Time]                                        ; times the time
  movss     [Step], xmm0                                        ; this is the step
  lea       rcx, [Player]                                       ; load address of the place
  mov       edx, 1                                              ; axis 1, up and down
  call      Try_Move                                            ; move, if there is room
.Move_Player_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Reads the time of this picture.
;
; @details After a long break the steps would be too large.
;
; @param   None
; @retval  None
;
Read_Time:
.Read_Time_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      GetFrameTime                                        ; seconds since the last picture
  minss     xmm0, [Time_Most]                                   ; never more than this
  movss     [Time], xmm0                                        ; keep it for all steps
.Read_Time_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Looks at the tile below the player.
;
; @details A chip is taken, an open exit ends the game.
;
; @param   None
; @retval  None
;
Take_Things:
.Take_Things_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cvttss2si ecx, [Player]                                       ; load the column
  add       ecx, SIZE/2                                         ; go to the center
  cvttss2si edx, [Player+4]                                     ; load the row
  add       edx, SIZE/2                                         ; go to the center
  call      Find_Tile                                           ; which letter is there?
  cmp       byte [rax], 'o'                                     ; is it a chip?
  je        .Take_Things_Chip                                   ; yes, take it
  cmp       byte [rax], 'O'                                     ; is it the open exit?
  jne       .Take_Things_Pop_Registers                          ; no, nothing to do
  mov       dword [State], WON                                  ; the player has won
  jmp       .Take_Things_Pop_Registers                          ; done
.Take_Things_Chip:
  mov       byte [rax], '.'                                     ; the tile is empty now
  add       dword [Score], 10                                   ; ten points
  dec       dword [Chips]                                       ; one chip less
  jnz       .Take_Things_Pop_Registers                          ; there are more
  mov       rax, [Exit]                                         ; load address of the exit
  mov       byte [rax], 'O'                                     ; open it
.Take_Things_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Moves all guards.
;
; @details At a wall a guard turns around.
;
; @param   None
; @retval  None
;
Move_Guards:
.Move_Guards_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Guards]                                       ; begin with the first guard
  mov       r12d, [Guard_Count]                                 ; load the count
.Move_Guards_Next:
  cmp       r12d, 0                                             ; is one left?
  je        .Move_Guards_Pop_Registers                          ; no, done
  movss     xmm0, [rbx+Guard.way]                               ; forward or back
  mulss     xmm0, [Guard_Speed]                                 ; times the speed
  mulss     xmm0, [Time]                                        ; times the time
  movss     [Step], xmm0                                        ; this is the step
  mov       rcx, rbx                                            ; load address of the place
  mov       edx, [rbx+Guard.axis]                               ; load the axis
  call      Try_Move                                            ; move, if there is room
  cmp       eax, 0                                              ; was there a wall?
  jne       .Move_Guards_Touch                                  ; no, go on
  xor       dword [rbx+Guard.way], 0x80000000                   ; turn the sign
.Move_Guards_Touch:
  mov       rcx, rbx                                            ; load address of the guard
  call      Check_Touch                                         ; does it catch the player?
  add       rbx, Guard_size                                     ; go to the next guard
  dec       r12d                                                ; one guard less
  jmp       .Move_Guards_Next                                   ; repeat for all
.Move_Guards_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks if a guard has caught the player.
;
; @details The squares are compared, so no root is needed.
;
; @param   rcx  address of the guard
; @retval  None
;
Check_Touch:
.Check_Touch_Measure:
  movss     xmm0, [Player]                                      ; load column of the player
  subss     xmm0, [rcx]                                         ; how far to the side?
  mulss     xmm0, xmm0                                          ; its square
  movss     xmm1, [Player+4]                                    ; load row of the player
  subss     xmm1, [rcx+4]                                       ; how far up or down?
  mulss     xmm1, xmm1                                          ; its square
  addss     xmm0, xmm1                                          ; square of the distance
  ucomiss   xmm0, [Touch]                                       ; is it near enough?
  ja        .Check_Touch_Done                                   ; no, all is well
  mov       rax, [Start]                                        ; load the first place
  mov       [Player], rax                                       ; the player goes back there
  dec       dword [Lives]                                       ; one life less
  jnz       .Check_Touch_Done                                   ; there is one left
  mov       dword [State], LOST                                 ; the game is over
.Check_Touch_Done:
  ret                                                           ; return to caller

;
; @brief   Does one step of the game.
;
; @details Outside of the game only the space bar counts.
;
; @param   None
; @retval  None
;
Play:
.Play_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cmp       dword [State], PLAY                                 ; is the game running?
  je        .Play_Run                                           ; yes, go there
  mov       ecx, SPACE                                          ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .Play_Pop_Registers                                 ; yes, wait
  call      Start_Game                                          ; begin
  jmp       .Play_Pop_Registers                                 ; done
.Play_Run:
  call      Read_Time                                           ; how much time has passed?
  call      Move_Player                                         ; move the player
  call      Take_Things                                         ; what is below them?
  call      Move_Guards                                         ; move the guards
  movss     xmm0, [Rest]                                        ; load the time that is left
  subss     xmm0, [Time]                                        ; the time goes by
  movss     [Rest], xmm0                                        ; keep it
  xorps     xmm1, xmm1                                          ; load 0
  ucomiss   xmm0, xmm1                                          ; is there time left?
  ja        .Play_Pop_Registers                                 ; yes, go on
  mov       dword [State], LOST                                 ; no, the game is over
.Play_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws all tiles of the map.
;
; @details A tile is one letter.
;
; @param   None
; @retval  None
;
Draw_Map:
.Draw_Map_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with tile 0
.Draw_Map_Next:
  mov       ecx, ebx                                            ; load the number of the tile
  call      Draw_Tile                                           ; draw it
  inc       ebx                                                 ; go to the next tile
  cmp       ebx, COLUMNS*ROWS                                   ; compare with the count
  jl        .Draw_Map_Next                                      ; repeat for all
.Draw_Map_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws one tile as a box.
;
; @details A table says how each letter looks.
;
; @param   ecx  number of the tile
; @retval  None
;
Draw_Tile:
.Draw_Tile_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       eax, ecx                                            ; load the number
  lea       r10, [Map]                                          ; load address of the map
  movzx     r10d, byte [r10+rax]                                ; load the letter
  lea       r11, [Looks]                                        ; begin with the first look
.Draw_Tile_Search:
  cmp       r10d, [r11+Look.letter]                             ; is it this letter?
  je        .Draw_Tile_Found                                    ; yes, draw it
  add       r11, Look_size                                      ; go to the next look
  lea       rcx, [Looks_End]                                    ; load address behind the table
  cmp       r11, rcx                                            ; compare both
  jb        .Draw_Tile_Search                                   ; look again
  jmp       .Draw_Tile_Pop_Registers                            ; this letter is not drawn
.Draw_Tile_Found:
  mov       r10d, [r11+Look.gap]                                ; load the gap
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, COLUMNS                                        ; load the tiles of a row
  div       ecx                                                 ; eax is the row, edx the column
  imul      edx, edx, TILE                                      ; column in pixels
  add       edx, r10d                                           ; and the gap
  imul      eax, eax, TILE                                      ; row in pixels
  lea       eax, [rax+r10+TOP]                                  ; the gap, and the lines above
  mov       ecx, edx                                            ; load the left edge
  mov       edx, eax                                            ; load the top edge
  mov       r8d, TILE                                           ; load the size of a tile
  sub       r8d, r10d                                           ; without the gap on the left
  sub       r8d, r10d                                           ; without the gap on the right
  mov       r9d, r8d                                            ; the height is the same
  mov       eax, [r11+Look.color]                               ; load the color
  mov       [rsp+32], eax                                       ; it is place 5
  call      DrawRectangle                                       ; draw the tile
.Draw_Tile_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws the player or a guard.
;
; @details The place is given in pixels of the map.
;
; @param   rcx  address of the place
; @param   edx  color
; @retval  None
;
Draw_Thing:
.Draw_Thing_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       rax, rcx                                            ; keep the address
  mov       [rsp+32], edx                                       ; the color is place 5
  cvttss2si ecx, [rax]                                          ; load the column
  cvttss2si edx, [rax+4]                                        ; load the row
  add       edx, TOP                                            ; the map begins lower
  mov       r8d, SIZE                                           ; load the width
  mov       r9d, SIZE                                           ; load the height
  call      DrawRectangle                                       ; draw the box
.Draw_Thing_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Writes a number with six digits.
;
; @details The digits are written from the back to the front.
;
; @param   ecx  the number
; @param   rdx  address of the room
; @retval  None
;
Write_Score:
.Write_Score_Start:
  mov       eax, ecx                                            ; load the number
  mov       r10, rdx                                            ; keep the address
  mov       r11d, 10                                            ; load the divisor
  mov       ecx, 5                                              ; begin with the last place
.Write_Score_Next:
  xor       edx, edx                                            ; clear the upper half
  div       r11d                                                ; take the last digit off
  add       edx, '0'                                            ; make it a letter
  mov       [r10+rcx], dl                                       ; store it
  dec       ecx                                                 ; go one place back
  jns       .Write_Score_Next                                   ; repeat until place 0 is written
  ret                                                           ; return to caller

;
; @brief   Draws one picture of the game.
;
; @details The map first, then the things, then the text.
;
; @param   None
; @retval  None
;
Draw_Game:
.Draw_Game_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  call      Draw_Map                                            ; draw all tiles
  lea       rbx, [Guards]                                       ; begin with the first guard
  mov       r12d, [Guard_Count]                                 ; load the count
.Draw_Game_Guard:
  cmp       r12d, 0                                             ; is one left?
  je        .Draw_Game_Player                                   ; no, go on
  mov       rcx, rbx                                            ; load address of the place
  mov       edx, RED                                            ; load the color
  call      Draw_Thing                                          ; draw the guard
  add       rbx, Guard_size                                     ; go to the next guard
  dec       r12d                                                ; one guard less
  jmp       .Draw_Game_Guard                                    ; repeat for all
.Draw_Game_Player:
  cmp       dword [State], TITLE                                ; is this only the title?
  je        .Draw_Game_Text                                     ; yes, there is no player
  lea       rcx, [Player]                                       ; load address of the place
  mov       edx, GREEN                                          ; load the color
  call      Draw_Thing                                          ; draw the player
.Draw_Game_Text:
  call      Draw_Top                                            ; draw points and lives
  mov       eax, [State]                                        ; load the state
  lea       r10, [Messages]                                     ; load address of the table
  mov       rcx, [r10+rax*8]                                    ; load the text for it
  cmp       rcx, 0                                              ; is there one?
  je        .Draw_Game_Pop_Registers                            ; no, done
  mov       edx, 200                                            ; load the column
  mov       r8d, 16                                             ; load the row
  mov       r9d, 20                                             ; load the size of the letters
  mov       dword [rsp+32], WHITE                               ; load the color
  call      DrawText                                            ; draw the message
.Draw_Game_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws the points and the lives.
;
; @details Each life is a small box.
;
; @param   None
; @retval  None
;
Draw_Top:
.Draw_Top_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  mov       ecx, [Score]                                        ; load the points
  lea       rdx, [Digits]                                       ; load address of the room
  call      Write_Score                                         ; make a text
  lea       rcx, [Digits]                                       ; load address of the text
  mov       edx, 16                                             ; column
  mov       r8d, 16                                             ; row
  mov       r9d, 20                                             ; size of the letters
  mov       dword [rsp+32], GOLD                                ; color
  call      DrawText                                            ; draw the text
  movss     xmm0, [Rest]                                        ; load the time that is left
  mulss     xmm0, [Pixels]                                      ; make pixels out of it
  cvttss2si r8d, xmm0                                           ; the width of the bar
  mov       ecx, 20                                             ; load the left edge
  mov       edx, 42                                             ; load the top edge
  mov       r9d, 4                                              ; load the height
  mov       dword [rsp+32], GOLD                                ; load the color
  call      DrawRectangle                                       ; draw the time
  mov       ebx, [Lives]                                        ; load the lives
.Draw_Top_Next:
  dec       ebx                                                 ; one life less
  js        .Draw_Top_Pop_Registers                             ; none is left
  imul      eax, ebx, 24                                        ; 24 pixels for each life
  mov       ecx, 600                                            ; the first one is on the right
  sub       ecx, eax                                            ; the others are left of it
  mov       edx, 16                                             ; load the top edge
  mov       r8d, 16                                             ; load the width
  mov       r9d, 16                                             ; load the height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw one life
  jmp       .Draw_Top_Next                                      ; repeat for all
.Draw_Top_Pop_Registers:
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Runs the game until somebody closes the window.
;
; @details First one step, then one picture.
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
  call      Play                                                ; one step of the game
  call      Draw_Game                                           ; one picture
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                        | **What it does**                                             |
| -------- | ----------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern BeginDrawing`                           | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`                        | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`                            | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawRectangle`                          | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern DrawText`                               | `DrawText` is not in this file. The linker finds it in a library. |
| 19       | `extern EndDrawing`                             | `EndDrawing` is not in this file. The linker finds it in a library. |
| 20       | `extern GetFrameTime`                           | `GetFrameTime` is not in this file. The linker finds it in a library. |
| 21       | `extern InitWindow`                             | `InitWindow` is not in this file. The linker finds it in a library. |
| 22       | `extern IsKeyDown`                              | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 23       | `extern IsKeyPressed`                           | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 24       | `extern SetTargetFPS`                           | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 25       | `extern WindowShouldClose`                      | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 27       | `global main`                                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 29       | `WIDTH equ 640`                                 | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 30       | `HEIGHT equ 400`                                | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `NIGHT equ 0xFF0E0C08`                          | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 32       | `GREEN equ 0xFF88FF39`                          | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 33       | `RED equ 0xFF3C28E6`                            | It gives a number a name: `RED` means `0xFF3C28E6` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 34       | `GOLD equ 0xFF32BEFA`                           | It gives a number a name: `GOLD` means `0xFF32BEFA` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 35       | `WHITE equ 0xFFEEF0EB`                          | It gives a number a name: `WHITE` means `0xFFEEF0EB` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 36       | `GRAY equ 0xFF5A5446`                           | It gives a number a name: `GRAY` means `0xFF5A5446` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 37       | `DARK equ 0xFF2D2A23`                           | It gives a number a name: `DARK` means `0xFF2D2A23` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `LEFT equ 263`                                  | It gives a number a name: `LEFT` means `263` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 39       | `RIGHT equ 262`                                 | It gives a number a name: `RIGHT` means `262` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 40       | `UP equ 265`                                    | It gives a number a name: `UP` means `265` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 41       | `DOWN equ 264`                                  | It gives a number a name: `DOWN` means `264` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 42       | `SPACE equ 32`                                  | It gives a number a name: `SPACE` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 43       | `TILE equ 32`                                   | It gives a number a name: `TILE` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 44       | `COLUMNS equ 20`                                | It gives a number a name: `COLUMNS` means `20` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 45       | `ROWS equ 11`                                   | It gives a number a name: `ROWS` means `11` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 46       | `TOP equ 48`                                    | It gives a number a name: `TOP` means `48` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 47       | `SIZE equ 22`                                   | It gives a number a name: `SIZE` means `22` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 48       | `MARGIN equ 5`                                  | It gives a number a name: `MARGIN` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 50       | `TITLE equ 0`                                   | It gives a number a name: `TITLE` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 51       | `PLAY equ 1`                                    | It gives a number a name: `PLAY` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 52       | `WON equ 2`                                     | It gives a number a name: `WON` means `2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 53       | `LOST equ 3`                                    | It gives a number a name: `LOST` means `3` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 54       | `MOST equ 8`                                    | It gives a number a name: `MOST` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 56       | `struc Look`                                    | It begins the plan of a thing with several fields, called `Look`. It makes no bytes. NASM only counts the distances of the fields. |
| 57       | `.letter:`                                      | A name for this place inside the data.                       |
| 58       | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 59       | `.gap:`                                         | A name for this place inside the data.                       |
| 60       | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 61       | `.color:`                                       | A name for this place inside the data.                       |
| 62       | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 63       | `endstruc`                                      | The plan ends here. NASM now also knows `Look_size`, the number of bytes of one whole thing. |
| 65       | `struc Guard`                                   | It begins the plan of a thing with several fields, called `Guard`. It makes no bytes. NASM only counts the distances of the fields. |
| 66       | `.place:`                                       | A name for this place inside the data.                       |
| 67       | `resd 2`                                        | It reserves room in memory: `2` times 4 bytes. It is 0 when the program starts. |
| 68       | `.axis:`                                        | A name for this place inside the data.                       |
| 69       | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 70       | `.way:`                                         | A name for this place inside the data.                       |
| 71       | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 72       | `endstruc`                                      | The plan ends here. NASM now also knows `Guard_size`, the number of bytes of one whole thing. |
| 78       | `section .data`                                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 79       | `Title:`                                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 80       | `db "Data Run", 0`                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 81       | `Level:`                                        | A name for the memory that follows. In the code, `Level` is the address of its first byte, and `[Level]` is what lies there. |
| 82       | `db "####################"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 83       | `db "#P..#....o...#....o#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 84       | `db "#.#.#.####.#.#.##.##"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 85       | `db "#.#...#o...#...#...#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 86       | `db "#.#####.##.#####.#.#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 87       | `db "#...h.........h..#o#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 88       | `db "#.###.####.###.##..#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 89       | `db "#o#...#...v#...#...#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 90       | `db "###.#.#.##.#.#.#.#.#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 91       | `db "#...#o..#o...#...#E#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 92       | `db "####################"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 93       | `Looks:`                                        | A name for the memory that follows. In the code, `Looks` is the address of its first byte, and `[Looks]` is what lies there. |
| 94       | `dd '#', 1, GRAY`                               | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 95       | `dd 'o', 12, GOLD`                              | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 96       | `dd 'E', 4, DARK`                               | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 97       | `dd 'O', 4, WHITE`                              | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 98       | `Looks_End:`                                    | A name for the memory that follows. In the code, `Looks_End` is the address of its first byte, and `[Looks_End]` is what lies there. |
| 99       | `Messages:`                                     | A name for the memory that follows. In the code, `Messages` is the address of its first byte, and `[Messages]` is what lies there. |
| 100      | `dq Text_Title, 0, Text_Won, Text_Lost`         | It writes 4 numbers into memory. `dq` means 8 bytes for each number. |
| 101      | `Text_Title:`                                   | A name for the memory that follows. In the code, `Text_Title` is the address of its first byte, and `[Text_Title]` is what lies there. |
| 102      | `db "DATA RUN - PRESS SPACE", 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 103      | `Text_Won:`                                     | A name for the memory that follows. In the code, `Text_Won` is the address of its first byte, and `[Text_Won]` is what lies there. |
| 104      | `db "YOU GOT IT ALL", 0`                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 105      | `Text_Lost:`                                    | A name for the memory that follows. In the code, `Text_Lost` is the address of its first byte, and `[Text_Lost]` is what lies there. |
| 106      | `db "THEY CAUGHT YOU", 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 107      | `Speed:`                                        | A name for the memory that follows. In the code, `Speed` is the address of its first byte, and `[Speed]` is what lies there. |
| 108      | `dd 120.0`                                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 109      | `Time_Most:`                                    | A name for the memory that follows. In the code, `Time_Most` is the address of its first byte, and `[Time_Most]` is what lies there. |
| 110      | `dd 0.05`                                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 111      | `Guard_Speed:`                                  | A name for the memory that follows. In the code, `Guard_Speed` is the address of its first byte, and `[Guard_Speed]` is what lies there. |
| 112      | `dd 90.0`                                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 113      | `Touch:`                                        | A name for the memory that follows. In the code, `Touch` is the address of its first byte, and `[Touch]` is what lies there. |
| 114      | `dd 400.0`                                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 115      | `State:`                                        | A name for the memory that follows. In the code, `State` is the address of its first byte, and `[State]` is what lies there. |
| 116      | `dd TITLE`                                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 117      | `Limit:`                                        | A name for the memory that follows. In the code, `Limit` is the address of its first byte, and `[Limit]` is what lies there. |
| 118      | `dd 60.0`                                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 119      | `Pixels:`                                       | A name for the memory that follows. In the code, `Pixels` is the address of its first byte, and `[Pixels]` is what lies there. |
| 120      | `dd 10.0`                                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 126      | `section .bss`                                  | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 127      | `Map:`                                          | A name for the memory that follows. In the code, `Map` is the address of its first byte, and `[Map]` is what lies there. |
| 128      | `resb COLUMNS*ROWS`                             | It reserves room in memory: `COLUMNS*ROWS` times 1 byte. It is 0 when the program starts. |
| 129      | `Digits:`                                       | A name for the memory that follows. In the code, `Digits` is the address of its first byte, and `[Digits]` is what lies there. |
| 130      | `resb 8`                                        | It reserves room in memory: `8` times 1 byte. It is 0 when the program starts. |
| 131      | `alignb 8`                                      | It leaves bytes empty until the address is divisible by 8.   |
| 132      | `Exit:`                                         | A name for the memory that follows. In the code, `Exit` is the address of its first byte, and `[Exit]` is what lies there. |
| 133      | `resq 1`                                        | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 134      | `Player:`                                       | A name for the memory that follows. In the code, `Player` is the address of its first byte, and `[Player]` is what lies there. |
| 135      | `resd 2`                                        | It reserves room in memory: `2` times 4 bytes. It is 0 when the program starts. |
| 136      | `Start:`                                        | A name for the memory that follows. In the code, `Start` is the address of its first byte, and `[Start]` is what lies there. |
| 137      | `resd 2`                                        | It reserves room in memory: `2` times 4 bytes. It is 0 when the program starts. |
| 138      | `Guards:`                                       | A name for the memory that follows. In the code, `Guards` is the address of its first byte, and `[Guards]` is what lies there. |
| 139      | `resb MOST*Guard_size`                          | It reserves room in memory: `MOST*Guard_size` times 1 byte. It is 0 when the program starts. |
| 140      | `Guard_Count:`                                  | A name for the memory that follows. In the code, `Guard_Count` is the address of its first byte, and `[Guard_Count]` is what lies there. |
| 141      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 142      | `Score:`                                        | A name for the memory that follows. In the code, `Score` is the address of its first byte, and `[Score]` is what lies there. |
| 143      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 144      | `Lives:`                                        | A name for the memory that follows. In the code, `Lives` is the address of its first byte, and `[Lives]` is what lies there. |
| 145      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 146      | `Chips:`                                        | A name for the memory that follows. In the code, `Chips` is the address of its first byte, and `[Chips]` is what lies there. |
| 147      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 148      | `Time:`                                         | A name for the memory that follows. In the code, `Time` is the address of its first byte, and `[Time]` is what lies there. |
| 149      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 150      | `Step:`                                         | A name for the memory that follows. In the code, `Step` is the address of its first byte, and `[Step]` is what lies there. |
| 151      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 152      | `Rest:`                                         | A name for the memory that follows. In the code, `Rest` is the address of its first byte, and `[Rest]` is what lies there. |
| 153      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 159      | `section .text`                                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 169      | `Start_Game:`                                   | The function `Start_Game` begins here. What it does: Begins a new game. |
| 170      | `.Start_Game_Push_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Game_Push_Registers`. |
| 171      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 172      | `sub rsp, 32`                                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 173      | `mov dword [Score], 0`                          | It copies the number 0 into the memory at the place that is called `Score` (4 bytes). The old number there is gone. No flag changes. |
| 174      | `mov dword [Lives], 3`                          | It copies the number 3 into the memory at the place that is called `Lives` (4 bytes). The old number there is gone. No flag changes. |
| 175      | `mov dword [Chips], 0`                          | It copies the number 0 into the memory at the place that is called `Chips` (4 bytes). The old number there is gone. No flag changes. |
| 176      | `mov dword [Guard_Count], 0`                    | It copies the number 0 into the memory at the place that is called `Guard_Count` (4 bytes). The old number there is gone. No flag changes. |
| 177      | `mov dword [State], PLAY`                       | It copies the number `PLAY` (that is 1) into the memory at the place that is called `State` (4 bytes). The old number there is gone. No flag changes. |
| 178      | `movss xmm0, [Limit]`                           | It reads a float (4 bytes) from the memory at the place that is called `Limit` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 179      | `movss [Rest], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Rest`. No flag changes. |
| 180      | `xor ebx, ebx`                                  | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 181      | `.Start_Game_Next:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Game_Next`. |
| 182      | `lea r10, [Level]`                              | It works out the address of `Level` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 183      | `mov ecx, ebx`                                  | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 184      | `movzx edx, byte [r10+rbx]`                     | It copies the number in memory at the address in `r10` plus `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 185      | `call Put_Letter`                               | It calls the function `Put_Letter`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Put_Letter`. When `Put_Letter` is done, its `ret` comes back to the next line. What `Put_Letter` does: Puts one letter of the level into the map. |
| 186      | `inc ebx`                                       | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 187      | `cmp ebx, COLUMNS*ROWS`                         | It compares the number in `ebx` (4 bytes) with the number `COLUMNS*ROWS`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 188      | `jl .Start_Game_Next`                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Start_Game_Next`. If no, it simply goes on with the next line. |
| 189      | `.Start_Game_Pop_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Game_Pop_Registers`. |
| 190      | `add rsp, 32`                                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 191      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 192      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 203      | `Put_Letter:`                                   | The function `Put_Letter` begins here. What it does: Puts one letter of the level into the map. |
| 204      | `.Put_Letter_Push_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Push_Registers`. |
| 205      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 206      | `sub rsp, 32`                                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 207      | `mov r10d, ecx`                                 | It copies the number in `ecx` into `r10d`. `ecx` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 208      | `mov r11d, edx`                                 | It copies the number in `edx` into `r11d`. `edx` keeps its number, the old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 209      | `lea rbx, [Map]`                                | It works out the address of `Map` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 210      | `add rbx, r10`                                  | It adds the number in `r10` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 211      | `mov byte [rbx], '.'`                           | It copies the letter . (code 46) into the memory at the address in `rbx` (1 byte). The old number there is gone. No flag changes. |
| 212      | `mov eax, r10d`                                 | It copies the number in `r10d` into `eax`. `r10d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 213      | `xor edx, edx`                                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 214      | `mov ecx, COLUMNS`                              | It puts the number `COLUMNS` (that is 20) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 215      | `div ecx`                                       | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 216      | `imul edx, edx, TILE`                           | It multiplies the number in `edx` by the number `TILE` (that is 32) and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 217      | `add edx, MARGIN`                               | It adds the number `MARGIN` (that is 5) to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 218      | `cvtsi2ss xmm0, edx`                            | It makes a float from the whole number: it takes the number in `edx` and puts the result into `xmm0`. No flag changes. |
| 219      | `imul eax, eax, TILE`                           | It multiplies the number in `eax` by the number `TILE` (that is 32) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 220      | `add eax, MARGIN`                               | It adds the number `MARGIN` (that is 5) to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 221      | `cvtsi2ss xmm1, eax`                            | It makes a float from the whole number: it takes the number in `eax` and puts the result into `xmm1`. No flag changes. |
| 222      | `cmp r11d, 'P'`                                 | It compares the number in `r11d` (4 bytes) with the letter P (code 80). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 223      | `je .Put_Letter_Player`                         | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_Letter_Player`. If no, it simply goes on with the next line. |
| 224      | `cmp r11d, 'h'`                                 | It compares the number in `r11d` (4 bytes) with the letter h (code 104). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 225      | `je .Put_Letter_Guard`                          | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_Letter_Guard`. If no, it simply goes on with the next line. |
| 226      | `cmp r11d, 'v'`                                 | It compares the number in `r11d` (4 bytes) with the letter v (code 118). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 227      | `je .Put_Letter_Guard`                          | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_Letter_Guard`. If no, it simply goes on with the next line. |
| 228      | `mov [rbx], r11b`                               | It copies the number in `r11b` into the memory at the address in `rbx` (1 byte). The old number there is gone. No flag changes. |
| 229      | `cmp r11d, 'E'`                                 | It compares the number in `r11d` (4 bytes) with the letter E (code 69). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 230      | `jne .Put_Letter_Chip`                          | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Put_Letter_Chip`. If no, it simply goes on with the next line. |
| 231      | `mov [Exit], rbx`                               | It copies the number in `rbx` into the memory at the place that is called `Exit` (8 bytes). The old number there is gone. No flag changes. |
| 232      | `.Put_Letter_Chip:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Chip`. |
| 233      | `cmp r11d, 'o'`                                 | It compares the number in `r11d` (4 bytes) with the letter o (code 111). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 234      | `jne .Put_Letter_Pop_Registers`                 | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Put_Letter_Pop_Registers`. If no, it simply goes on with the next line. |
| 235      | `inc dword [Chips]`                             | It adds 1 to the memory at the place that is called `Chips` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 236      | `jmp .Put_Letter_Pop_Registers`                 | It jumps to `.Put_Letter_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 237      | `.Put_Letter_Player:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Player`. |
| 238      | `movss [Player], xmm0`                          | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Player`. No flag changes. |
| 239      | `movss [Player+4], xmm1`                        | It copies the float (4 bytes) in `xmm1` into the memory at the address of `Player` plus 4. No flag changes. |
| 240      | `mov rax, [Player]`                             | It goes to the memory at the place that is called `Player`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 241      | `mov [Start], rax`                              | It copies the number in `rax` into the memory at the place that is called `Start` (8 bytes). The old number there is gone. No flag changes. |
| 242      | `jmp .Put_Letter_Pop_Registers`                 | It jumps to `.Put_Letter_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 243      | `.Put_Letter_Guard:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Guard`. |
| 244      | `mov eax, [Guard_Count]`                        | It goes to the memory at the place that is called `Guard_Count`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 245      | `inc dword [Guard_Count]`                       | It adds 1 to the memory at the place that is called `Guard_Count` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 246      | `imul eax, eax, Guard_size`                     | It multiplies the number in `eax` by `Guard_size` (the bytes of one whole `Guard`) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 247      | `lea rbx, [Guards]`                             | It works out the address of `Guards` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 248      | `add rbx, rax`                                  | It adds the number in `rax` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 249      | `movss [rbx+Guard.place], xmm0`                 | It copies the float (4 bytes) in `xmm0` into the memory at the address in `rbx` plus the distance of the field `Guard.place`. No flag changes. |
| 250      | `movss [rbx+Guard.place+4], xmm1`               | It copies the float (4 bytes) in `xmm1` into the memory at the address in `rbx` plus the distance of the field `Guard.place` plus 4. No flag changes. |
| 251      | `xor eax, eax`                                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 252      | `cmp r11d, 'v'`                                 | It compares the number in `r11d` (4 bytes) with the letter v (code 118). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 253      | `sete al`                                       | It writes 1 into `al` if both numbers were equal (ZF is 1), and 0 if not. No flag changes. |
| 254      | `mov [rbx+Guard.axis], eax`                     | It copies the number in `eax` into the memory at the address in `rbx` plus the distance of the field `Guard.axis` (4 bytes). The old number there is gone. No flag changes. |
| 255      | `mov dword [rbx+Guard.way], __?float32?__(1.0)` | It copies the number `__?float32?__(1.0)` into the memory at the address in `rbx` plus the distance of the field `Guard.way` (4 bytes). The old number there is gone. No flag changes. |
| 256      | `.Put_Letter_Pop_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Pop_Registers`. |
| 257      | `add rsp, 32`                                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 258      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 259      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 270      | `Read_Axis:`                                    | The function `Read_Axis` begins here. What it does: Turns two keys into a direction. |
| 271      | `.Read_Axis_Push_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Axis_Push_Registers`. |
| 272      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 273      | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 274      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 275      | `mov ebx, edx`                                  | It copies the number in `edx` into `ebx`. `edx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 276      | `call IsKeyDown`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 277      | `movzx r12d, al`                                | It copies the number in `al` (1 byte) into the larger register `r12d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 278      | `mov ecx, ebx`                                  | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 279      | `call IsKeyDown`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 280      | `movzx eax, al`                                 | It copies the number in `al` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 281      | `sub eax, r12d`                                 | It subtracts the number in `r12d` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 282      | `cvtsi2ss xmm0, eax`                            | It makes a float from the whole number: it takes the number in `eax` and puts the result into `xmm0`. No flag changes. |
| 283      | `.Read_Axis_Pop_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Axis_Pop_Registers`. |
| 284      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 285      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 286      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 287      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 298      | `Find_Tile:`                                    | The function `Find_Tile` begins here. What it does: Finds the letter at a place of the map. |
| 299      | `.Find_Tile_Calculate:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Tile_Calculate`. |
| 300      | `shr ecx, 5`                                    | It moves all bits of `ecx` 5 places to the right. Zeros come in at the left. That is the same as dividing by 32, and the rest is lost. Writing to `ecx` sets the upper half of `rcx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 301      | `shr edx, 5`                                    | It moves all bits of `edx` 5 places to the right. Zeros come in at the left. That is the same as dividing by 32, and the rest is lost. Writing to `edx` sets the upper half of `rdx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 302      | `imul edx, edx, COLUMNS`                        | It multiplies the number in `edx` by the number `COLUMNS` (that is 20) and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 303      | `add edx, ecx`                                  | It adds the number in `ecx` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 304      | `lea rax, [Map]`                                | It works out the address of `Map` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 305      | `add rax, rdx`                                  | It adds the number in `rdx` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 306      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 316      | `Is_Free:`                                      | The function `Is_Free` begins here. What it does: Asks if a player or a guard can stand at a place. |
| 317      | `.Is_Free_Push_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Push_Registers`. |
| 318      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 319      | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 320      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 321      | `mov rbx, rcx`                                  | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 322      | `xor r12d, r12d`                                | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 323      | `.Is_Free_Next:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Next`. |
| 324      | `cvttss2si ecx, [rbx]`                          | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rbx` and puts the result into `ecx`. No flag changes. |
| 325      | `cvttss2si edx, [rbx+4]`                        | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rbx` plus 4 and puts the result into `edx`. No flag changes. |
| 326      | `test r12d, 1`                                  | It looks at the bits of `r12d` where the number 1 has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 327      | `jz .Is_Free_Row`                               | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Is_Free_Row`. If no, it simply goes on with the next line. |
| 328      | `add ecx, SIZE-1`                               | It adds the number `SIZE-1` to `ecx` (4 bytes). The sum stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 329      | `.Is_Free_Row:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Row`. |
| 330      | `test r12d, 2`                                  | It looks at the bits of `r12d` where the number 2 has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 331      | `jz .Is_Free_Look`                              | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Is_Free_Look`. If no, it simply goes on with the next line. |
| 332      | `add edx, SIZE-1`                               | It adds the number `SIZE-1` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 333      | `.Is_Free_Look:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Look`. |
| 334      | `call Find_Tile`                                | It calls the function `Find_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Tile`. When `Find_Tile` is done, its `ret` comes back to the next line. What `Find_Tile` does: Finds the letter at a place of the map. |
| 335      | `cmp byte [rax], '#'`                           | It compares the number in memory at the address in `rax` (1 byte) with the letter \# (code 35). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 336      | `je .Is_Free_Wall`                              | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Is_Free_Wall`. If no, it simply goes on with the next line. |
| 337      | `inc r12d`                                      | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 338      | `cmp r12d, 4`                                   | It compares the number in `r12d` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 339      | `jl .Is_Free_Next`                              | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Is_Free_Next`. If no, it simply goes on with the next line. |
| 340      | `mov eax, 1`                                    | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 341      | `jmp .Is_Free_Pop_Registers`                    | It jumps to `.Is_Free_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 342      | `.Is_Free_Wall:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Wall`. |
| 343      | `xor eax, eax`                                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 344      | `.Is_Free_Pop_Registers:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Pop_Registers`. |
| 345      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 346      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 347      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 348      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 359      | `Try_Move:`                                     | The function `Try_Move` begins here. What it does: Moves along one axis, if there is room. |
| 360      | `.Try_Move_Push_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Try_Move_Push_Registers`. |
| 361      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 362      | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 363      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 364      | `lea rbx, [rcx+rdx*4]`                          | It works out the address in `rcx` plus `rdx` times 4 and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 365      | `mov r12d, [rbx]`                               | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 366      | `movss xmm0, [Step]`                            | It reads a float (4 bytes) from the memory at the place that is called `Step` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 367      | `addss xmm0, [rbx]`                             | It adds the number in memory at the address in `rbx` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 368      | `movss [rbx], xmm0`                             | It copies the float (4 bytes) in `xmm0` into the memory at the address in `rbx`. No flag changes. |
| 369      | `call Is_Free`                                  | It calls the function `Is_Free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Is_Free`. When `Is_Free` is done, its `ret` comes back to the next line. What `Is_Free` does: Asks if a player or a guard can stand at a place. |
| 370      | `cmp eax, 0`                                    | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 371      | `jne .Try_Move_Pop_Registers`                   | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Try_Move_Pop_Registers`. If no, it simply goes on with the next line. |
| 372      | `mov [rbx], r12d`                               | It copies the number in `r12d` into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 373      | `.Try_Move_Pop_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Try_Move_Pop_Registers`. |
| 374      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 375      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 376      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 377      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 387      | `Move_Player:`                                  | The function `Move_Player` begins here. What it does: Moves the player with the arrow keys. |
| 388      | `.Move_Player_Push_Registers:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Player_Push_Registers`. |
| 389      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 390      | `mov ecx, LEFT`                                 | It puts the number `LEFT` (that is 263) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 391      | `mov edx, RIGHT`                                | It puts the number `RIGHT` (that is 262) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 392      | `call Read_Axis`                                | It calls the function `Read_Axis`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Axis`. When `Read_Axis` is done, its `ret` comes back to the next line. What `Read_Axis` does: Turns two keys into a direction. |
| 393      | `mulss xmm0, [Speed]`                           | It multiplies `xmm0` by the number in memory at the place that is called `Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 394      | `mulss xmm0, [Time]`                            | It multiplies `xmm0` by the number in memory at the place that is called `Time`. These are floats. The result stays in `xmm0`. No flag changes. |
| 395      | `movss [Step], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Step`. No flag changes. |
| 396      | `lea rcx, [Player]`                             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 397      | `mov edx, 0`                                    | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 398      | `call Try_Move`                                 | It calls the function `Try_Move`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try_Move`. When `Try_Move` is done, its `ret` comes back to the next line. What `Try_Move` does: Moves along one axis, if there is room. |
| 399      | `mov ecx, UP`                                   | It puts the number `UP` (that is 265) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 400      | `mov edx, DOWN`                                 | It puts the number `DOWN` (that is 264) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 401      | `call Read_Axis`                                | It calls the function `Read_Axis`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Axis`. When `Read_Axis` is done, its `ret` comes back to the next line. What `Read_Axis` does: Turns two keys into a direction. |
| 402      | `mulss xmm0, [Speed]`                           | It multiplies `xmm0` by the number in memory at the place that is called `Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 403      | `mulss xmm0, [Time]`                            | It multiplies `xmm0` by the number in memory at the place that is called `Time`. These are floats. The result stays in `xmm0`. No flag changes. |
| 404      | `movss [Step], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Step`. No flag changes. |
| 405      | `lea rcx, [Player]`                             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 406      | `mov edx, 1`                                    | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 407      | `call Try_Move`                                 | It calls the function `Try_Move`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try_Move`. When `Try_Move` is done, its `ret` comes back to the next line. What `Try_Move` does: Moves along one axis, if there is room. |
| 408      | `.Move_Player_Pop_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Player_Pop_Registers`. |
| 409      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 410      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 420      | `Read_Time:`                                    | The function `Read_Time` begins here. What it does: Reads the time of this picture. |
| 421      | `.Read_Time_Push_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Time_Push_Registers`. |
| 422      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 423      | `call GetFrameTime`                             | It calls the function `GetFrameTime`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetFrameTime`. When `GetFrameTime` is done, its `ret` comes back to the next line. What `GetFrameTime` does: gives the time of one picture. |
| 424      | `minss xmm0, [Time_Most]`                       | It compares the float in `xmm0` with the number in memory at the place that is called `Time_Most`, and keeps the smaller one in `xmm0`. There is no jump. No flag changes. |
| 425      | `movss [Time], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Time`. No flag changes. |
| 426      | `.Read_Time_Pop_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Time_Pop_Registers`. |
| 427      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 428      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 438      | `Take_Things:`                                  | The function `Take_Things` begins here. What it does: Looks at the tile below the player. |
| 439      | `.Take_Things_Push_Registers:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Push_Registers`. |
| 440      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 441      | `cvttss2si ecx, [Player]`                       | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the place that is called `Player` and puts the result into `ecx`. No flag changes. |
| 442      | `add ecx, SIZE/2`                               | It adds the number `SIZE/2` to `ecx` (4 bytes). The sum stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 443      | `cvttss2si edx, [Player+4]`                     | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address of `Player` plus 4 and puts the result into `edx`. No flag changes. |
| 444      | `add edx, SIZE/2`                               | It adds the number `SIZE/2` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 445      | `call Find_Tile`                                | It calls the function `Find_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Tile`. When `Find_Tile` is done, its `ret` comes back to the next line. What `Find_Tile` does: Finds the letter at a place of the map. |
| 446      | `cmp byte [rax], 'o'`                           | It compares the number in memory at the address in `rax` (1 byte) with the letter o (code 111). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 447      | `je .Take_Things_Chip`                          | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Things_Chip`. If no, it simply goes on with the next line. |
| 448      | `cmp byte [rax], 'O'`                           | It compares the number in memory at the address in `rax` (1 byte) with the letter O (code 79). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 449      | `jne .Take_Things_Pop_Registers`                | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Take_Things_Pop_Registers`. If no, it simply goes on with the next line. |
| 450      | `mov dword [State], WON`                        | It copies the number `WON` (that is 2) into the memory at the place that is called `State` (4 bytes). The old number there is gone. No flag changes. |
| 451      | `jmp .Take_Things_Pop_Registers`                | It jumps to `.Take_Things_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 452      | `.Take_Things_Chip:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Chip`. |
| 453      | `mov byte [rax], '.'`                           | It copies the letter . (code 46) into the memory at the address in `rax` (1 byte). The old number there is gone. No flag changes. |
| 454      | `add dword [Score], 10`                         | It adds the number 10 to the memory at the place that is called `Score` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 455      | `dec dword [Chips]`                             | It subtracts 1 from the memory at the place that is called `Chips` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 456      | `jnz .Take_Things_Pop_Registers`                | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Take_Things_Pop_Registers`. If no, it simply goes on with the next line. |
| 457      | `mov rax, [Exit]`                               | It goes to the memory at the place that is called `Exit`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 458      | `mov byte [rax], 'O'`                           | It copies the letter O (code 79) into the memory at the address in `rax` (1 byte). The old number there is gone. No flag changes. |
| 459      | `.Take_Things_Pop_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Pop_Registers`. |
| 460      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 461      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 471      | `Move_Guards:`                                  | The function `Move_Guards` begins here. What it does: Moves all guards. |
| 472      | `.Move_Guards_Push_Registers:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Push_Registers`. |
| 473      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 474      | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 475      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 476      | `lea rbx, [Guards]`                             | It works out the address of `Guards` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 477      | `mov r12d, [Guard_Count]`                       | It goes to the memory at the place that is called `Guard_Count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 478      | `.Move_Guards_Next:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Next`. |
| 479      | `cmp r12d, 0`                                   | It compares the number in `r12d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 480      | `je .Move_Guards_Pop_Registers`                 | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Move_Guards_Pop_Registers`. If no, it simply goes on with the next line. |
| 481      | `movss xmm0, [rbx+Guard.way]`                   | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Guard.way` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 482      | `mulss xmm0, [Guard_Speed]`                     | It multiplies `xmm0` by the number in memory at the place that is called `Guard_Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 483      | `mulss xmm0, [Time]`                            | It multiplies `xmm0` by the number in memory at the place that is called `Time`. These are floats. The result stays in `xmm0`. No flag changes. |
| 484      | `movss [Step], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Step`. No flag changes. |
| 485      | `mov rcx, rbx`                                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 486      | `mov edx, [rbx+Guard.axis]`                     | It goes to the memory at the address in `rbx` plus the distance of the field `Guard.axis`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 487      | `call Try_Move`                                 | It calls the function `Try_Move`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try_Move`. When `Try_Move` is done, its `ret` comes back to the next line. What `Try_Move` does: Moves along one axis, if there is room. |
| 488      | `cmp eax, 0`                                    | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 489      | `jne .Move_Guards_Touch`                        | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Move_Guards_Touch`. If no, it simply goes on with the next line. |
| 490      | `xor dword [rbx+Guard.way], 0x80000000`         | It turns every bit of the memory at the address in `rbx` plus the distance of the field `Guard.way` around where the number `0x80000000` (2147483648) has a 1, and leaves the others alone. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 491      | `.Move_Guards_Touch:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Touch`. |
| 492      | `mov rcx, rbx`                                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 493      | `call Check_Touch`                              | It calls the function `Check_Touch`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Check_Touch`. When `Check_Touch` is done, its `ret` comes back to the next line. What `Check_Touch` does: Asks if a guard has caught the player. |
| 494      | `add rbx, Guard_size`                           | It adds the number `Guard_size` (the bytes of one whole `Guard`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 495      | `dec r12d`                                      | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 496      | `jmp .Move_Guards_Next`                         | It jumps to `.Move_Guards_Next`, always, without a question. The program goes on there. No flag changes. |
| 497      | `.Move_Guards_Pop_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Pop_Registers`. |
| 498      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 499      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 500      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 501      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 511      | `Check_Touch:`                                  | The function `Check_Touch` begins here. What it does: Asks if a guard has caught the player. |
| 512      | `.Check_Touch_Measure:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Check_Touch_Measure`. |
| 513      | `movss xmm0, [Player]`                          | It reads a float (4 bytes) from the memory at the place that is called `Player` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 514      | `subss xmm0, [rcx]`                             | It subtracts the number in memory at the address in `rcx` from `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 515      | `mulss xmm0, xmm0`                              | It multiplies `xmm0` by the number in `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 516      | `movss xmm1, [Player+4]`                        | It reads a float (4 bytes) from the memory at the address of `Player` plus 4 into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 517      | `subss xmm1, [rcx+4]`                           | It subtracts the number in memory at the address in `rcx` plus 4 from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 518      | `mulss xmm1, xmm1`                              | It multiplies `xmm1` by the number in `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 519      | `addss xmm0, xmm1`                              | It adds the number in `xmm1` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 520      | `ucomiss xmm0, [Touch]`                         | It compares the float in `xmm0` with the number in memory at the place that is called `Touch`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 521      | `ja .Check_Touch_Done`                          | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.Check_Touch_Done`. If no, it simply goes on with the next line. |
| 522      | `mov rax, [Start]`                              | It goes to the memory at the place that is called `Start`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 523      | `mov [Player], rax`                             | It copies the number in `rax` into the memory at the place that is called `Player` (8 bytes). The old number there is gone. No flag changes. |
| 524      | `dec dword [Lives]`                             | It subtracts 1 from the memory at the place that is called `Lives` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 525      | `jnz .Check_Touch_Done`                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Check_Touch_Done`. If no, it simply goes on with the next line. |
| 526      | `mov dword [State], LOST`                       | It copies the number `LOST` (that is 3) into the memory at the place that is called `State` (4 bytes). The old number there is gone. No flag changes. |
| 527      | `.Check_Touch_Done:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Check_Touch_Done`. |
| 528      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 538      | `Play:`                                         | The function `Play` begins here. What it does: Does one step of the game. |
| 539      | `.Play_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Play_Push_Registers`. |
| 540      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 541      | `cmp dword [State], PLAY`                       | It compares the number in memory at the place that is called `State` (4 bytes) with the number `PLAY` (that is 1). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 542      | `je .Play_Run`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Play_Run`. If no, it simply goes on with the next line. |
| 543      | `mov ecx, SPACE`                                | It puts the number `SPACE` (that is 32) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 544      | `call IsKeyPressed`                             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. |
| 545      | `test al, al`                                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 546      | `jz .Play_Pop_Registers`                        | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Play_Pop_Registers`. If no, it simply goes on with the next line. |
| 547      | `call Start_Game`                               | It calls the function `Start_Game`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Game`. When `Start_Game` is done, its `ret` comes back to the next line. What `Start_Game` does: Begins a new game. |
| 548      | `jmp .Play_Pop_Registers`                       | It jumps to `.Play_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 549      | `.Play_Run:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Play_Run`. |
| 550      | `call Read_Time`                                | It calls the function `Read_Time`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Time`. When `Read_Time` is done, its `ret` comes back to the next line. What `Read_Time` does: Reads the time of this picture. |
| 551      | `call Move_Player`                              | It calls the function `Move_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Player`. When `Move_Player` is done, its `ret` comes back to the next line. What `Move_Player` does: Moves the player with the arrow keys. |
| 552      | `call Take_Things`                              | It calls the function `Take_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Things`. When `Take_Things` is done, its `ret` comes back to the next line. What `Take_Things` does: Looks at the tile below the player. |
| 553      | `call Move_Guards`                              | It calls the function `Move_Guards`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Guards`. When `Move_Guards` is done, its `ret` comes back to the next line. What `Move_Guards` does: Moves all guards. |
| 554      | `movss xmm0, [Rest]`                            | It reads a float (4 bytes) from the memory at the place that is called `Rest` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 555      | `subss xmm0, [Time]`                            | It subtracts the number in memory at the place that is called `Time` from `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 556      | `movss [Rest], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Rest`. No flag changes. |
| 557      | `xorps xmm1, xmm1`                              | It compares `xmm1` with itself, bit by bit. Equal bits give 0, so all of `xmm1` becomes 0. That is 0.0 as a float. No flag changes. |
| 558      | `ucomiss xmm0, xmm1`                            | It compares the float in `xmm0` with the number in `xmm1`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 559      | `ja .Play_Pop_Registers`                        | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.Play_Pop_Registers`. If no, it simply goes on with the next line. |
| 560      | `mov dword [State], LOST`                       | It copies the number `LOST` (that is 3) into the memory at the place that is called `State` (4 bytes). The old number there is gone. No flag changes. |
| 561      | `.Play_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Play_Pop_Registers`. |
| 562      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 563      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 573      | `Draw_Map:`                                     | The function `Draw_Map` begins here. What it does: Draws all tiles of the map. |
| 574      | `.Draw_Map_Push_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Map_Push_Registers`. |
| 575      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 576      | `sub rsp, 32`                                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 577      | `xor ebx, ebx`                                  | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 578      | `.Draw_Map_Next:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Map_Next`. |
| 579      | `mov ecx, ebx`                                  | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 580      | `call Draw_Tile`                                | It calls the function `Draw_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Tile`. When `Draw_Tile` is done, its `ret` comes back to the next line. What `Draw_Tile` does: Draws one tile as a box. |
| 581      | `inc ebx`                                       | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 582      | `cmp ebx, COLUMNS*ROWS`                         | It compares the number in `ebx` (4 bytes) with the number `COLUMNS*ROWS`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 583      | `jl .Draw_Map_Next`                             | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Draw_Map_Next`. If no, it simply goes on with the next line. |
| 584      | `.Draw_Map_Pop_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Map_Pop_Registers`. |
| 585      | `add rsp, 32`                                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 586      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 587      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 597      | `Draw_Tile:`                                    | The function `Draw_Tile` begins here. What it does: Draws one tile as a box. |
| 598      | `.Draw_Tile_Push_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Push_Registers`. |
| 599      | `sub rsp, 56`                                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 600      | `mov eax, ecx`                                  | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 601      | `lea r10, [Map]`                                | It works out the address of `Map` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 602      | `movzx r10d, byte [r10+rax]`                    | It copies the number in memory at the address in `r10` plus `rax` (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 603      | `lea r11, [Looks]`                              | It works out the address of `Looks` and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 604      | `.Draw_Tile_Search:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Search`. |
| 605      | `cmp r10d, [r11+Look.letter]`                   | It compares the number in `r10d` (4 bytes) with the number in memory at the address in `r11` plus the distance of the field `Look.letter`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 606      | `je .Draw_Tile_Found`                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Tile_Found`. If no, it simply goes on with the next line. |
| 607      | `add r11, Look_size`                            | It adds the number `Look_size` (the bytes of one whole `Look`) to `r11` (8 bytes). The sum stays in `r11`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 608      | `lea rcx, [Looks_End]`                          | It works out the address of `Looks_End` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 609      | `cmp r11, rcx`                                  | It compares the number in `r11` (8 bytes) with the number in `rcx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 610      | `jb .Draw_Tile_Search`                          | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Draw_Tile_Search`. If no, it simply goes on with the next line. |
| 611      | `jmp .Draw_Tile_Pop_Registers`                  | It jumps to `.Draw_Tile_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 612      | `.Draw_Tile_Found:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Found`. |
| 613      | `mov r10d, [r11+Look.gap]`                      | It goes to the memory at the address in `r11` plus the distance of the field `Look.gap`, reads 4 bytes and copies them into `r10d`. The memory keeps its number. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 614      | `xor edx, edx`                                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 615      | `mov ecx, COLUMNS`                              | It puts the number `COLUMNS` (that is 20) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 616      | `div ecx`                                       | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 617      | `imul edx, edx, TILE`                           | It multiplies the number in `edx` by the number `TILE` (that is 32) and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 618      | `add edx, r10d`                                 | It adds the number in `r10d` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 619      | `imul eax, eax, TILE`                           | It multiplies the number in `eax` by the number `TILE` (that is 32) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 620      | `lea eax, [rax+r10+TOP]`                        | It works out the address in `rax` plus `r10` plus `TOP` (that is 48) and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 621      | `mov ecx, edx`                                  | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 622      | `mov edx, eax`                                  | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 623      | `mov r8d, TILE`                                 | It puts the number `TILE` (that is 32) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 624      | `sub r8d, r10d`                                 | It subtracts the number in `r10d` from `r8d` (4 bytes). The difference stays in `r8d`. Writing to `r8d` sets the upper half of `r8` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 625      | `sub r8d, r10d`                                 | It subtracts the number in `r10d` from `r8d` (4 bytes). The difference stays in `r8d`. Writing to `r8d` sets the upper half of `r8` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 626      | `mov r9d, r8d`                                  | It copies the number in `r8d` into `r9d`. `r8d` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 627      | `mov eax, [r11+Look.color]`                     | It goes to the memory at the address in `r11` plus the distance of the field `Look.color`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 628      | `mov [rsp+32], eax`                             | It copies the number in `eax` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 629      | `call DrawRectangle`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 630      | `.Draw_Tile_Pop_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Pop_Registers`. |
| 631      | `add rsp, 56`                                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 632      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 643      | `Draw_Thing:`                                   | The function `Draw_Thing` begins here. What it does: Draws the player or a guard. |
| 644      | `.Draw_Thing_Push_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Thing_Push_Registers`. |
| 645      | `sub rsp, 56`                                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 646      | `mov rax, rcx`                                  | It copies the number in `rcx` into `rax`. `rcx` keeps its number, the old number in `rax` is gone. No flag changes. |
| 647      | `mov [rsp+32], edx`                             | It copies the number in `edx` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 648      | `cvttss2si ecx, [rax]`                          | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rax` and puts the result into `ecx`. No flag changes. |
| 649      | `cvttss2si edx, [rax+4]`                        | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rax` plus 4 and puts the result into `edx`. No flag changes. |
| 650      | `add edx, TOP`                                  | It adds the number `TOP` (that is 48) to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 651      | `mov r8d, SIZE`                                 | It puts the number `SIZE` (that is 22) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 652      | `mov r9d, SIZE`                                 | It puts the number `SIZE` (that is 22) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 653      | `call DrawRectangle`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 654      | `.Draw_Thing_Pop_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Thing_Pop_Registers`. |
| 655      | `add rsp, 56`                                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 656      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 667      | `Write_Score:`                                  | The function `Write_Score` begins here. What it does: Writes a number with six digits. |
| 668      | `.Write_Score_Start:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Write_Score_Start`. |
| 669      | `mov eax, ecx`                                  | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 670      | `mov r10, rdx`                                  | It copies the number in `rdx` into `r10`. `rdx` keeps its number, the old number in `r10` is gone. No flag changes. |
| 671      | `mov r11d, 10`                                  | It puts the number 10 into `r11d`. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 672      | `mov ecx, 5`                                    | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 673      | `.Write_Score_Next:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Write_Score_Next`. |
| 674      | `xor edx, edx`                                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 675      | `div r11d`                                      | It divides the number in `edx` and `eax` together by the number in `r11d`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 676      | `add edx, '0'`                                  | It adds the letter 0 (code 48) to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 677      | `mov [r10+rcx], dl`                             | It copies the number in `dl` into the memory at the address in `r10` plus `rcx` (1 byte). The old number there is gone. No flag changes. |
| 678      | `dec ecx`                                       | It subtracts 1 from `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 679      | `jns .Write_Score_Next`                         | It asks: was the result 0 or more? The flags know it: yes means SF is 0. If yes, the program goes on at `.Write_Score_Next`. If no, it simply goes on with the next line. |
| 680      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 690      | `Draw_Game:`                                    | The function `Draw_Game` begins here. What it does: Draws one picture of the game. |
| 691      | `.Draw_Game_Push_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Push_Registers`. |
| 692      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 693      | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 694      | `sub rsp, 56`                                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 695      | `call Draw_Map`                                 | It calls the function `Draw_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Map`. When `Draw_Map` is done, its `ret` comes back to the next line. What `Draw_Map` does: Draws all tiles of the map. |
| 696      | `lea rbx, [Guards]`                             | It works out the address of `Guards` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 697      | `mov r12d, [Guard_Count]`                       | It goes to the memory at the place that is called `Guard_Count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 698      | `.Draw_Game_Guard:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Guard`. |
| 699      | `cmp r12d, 0`                                   | It compares the number in `r12d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 700      | `je .Draw_Game_Player`                          | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Game_Player`. If no, it simply goes on with the next line. |
| 701      | `mov rcx, rbx`                                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 702      | `mov edx, RED`                                  | It puts the number `RED` (that is 0xFF3C28E6) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 703      | `call Draw_Thing`                               | It calls the function `Draw_Thing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Thing`. When `Draw_Thing` is done, its `ret` comes back to the next line. What `Draw_Thing` does: Draws the player or a guard. |
| 704      | `add rbx, Guard_size`                           | It adds the number `Guard_size` (the bytes of one whole `Guard`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 705      | `dec r12d`                                      | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 706      | `jmp .Draw_Game_Guard`                          | It jumps to `.Draw_Game_Guard`, always, without a question. The program goes on there. No flag changes. |
| 707      | `.Draw_Game_Player:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Player`. |
| 708      | `cmp dword [State], TITLE`                      | It compares the number in memory at the place that is called `State` (4 bytes) with the number `TITLE` (that is 0). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 709      | `je .Draw_Game_Text`                            | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Game_Text`. If no, it simply goes on with the next line. |
| 710      | `lea rcx, [Player]`                             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 711      | `mov edx, GREEN`                                | It puts the number `GREEN` (that is 0xFF88FF39) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 712      | `call Draw_Thing`                               | It calls the function `Draw_Thing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Thing`. When `Draw_Thing` is done, its `ret` comes back to the next line. What `Draw_Thing` does: Draws the player or a guard. |
| 713      | `.Draw_Game_Text:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Text`. |
| 714      | `call Draw_Top`                                 | It calls the function `Draw_Top`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Top`. When `Draw_Top` is done, its `ret` comes back to the next line. What `Draw_Top` does: Draws the points and the lives. |
| 715      | `mov eax, [State]`                              | It goes to the memory at the place that is called `State`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 716      | `lea r10, [Messages]`                           | It works out the address of `Messages` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 717      | `mov rcx, [r10+rax*8]`                          | It goes to the memory at the address in `r10` plus `rax` times 8, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 718      | `cmp rcx, 0`                                    | It compares the number in `rcx` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 719      | `je .Draw_Game_Pop_Registers`                   | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Game_Pop_Registers`. If no, it simply goes on with the next line. |
| 720      | `mov edx, 200`                                  | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 721      | `mov r8d, 16`                                   | It puts the number 16 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 722      | `mov r9d, 20`                                   | It puts the number 20 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 723      | `mov dword [rsp+32], WHITE`                     | It copies the number `WHITE` (that is 0xFFEEF0EB) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 724      | `call DrawText`                                 | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. |
| 725      | `.Draw_Game_Pop_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Pop_Registers`. |
| 726      | `add rsp, 56`                                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 727      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 728      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 729      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 739      | `Draw_Top:`                                     | The function `Draw_Top` begins here. What it does: Draws the points and the lives. |
| 740      | `.Draw_Top_Push_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Top_Push_Registers`. |
| 741      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 742      | `sub rsp, 48`                                   | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 743      | `mov ecx, [Score]`                              | It goes to the memory at the place that is called `Score`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 744      | `lea rdx, [Digits]`                             | It works out the address of `Digits` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 745      | `call Write_Score`                              | It calls the function `Write_Score`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Write_Score`. When `Write_Score` is done, its `ret` comes back to the next line. What `Write_Score` does: Writes a number with six digits. |
| 746      | `lea rcx, [Digits]`                             | It works out the address of `Digits` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 747      | `mov edx, 16`                                   | It puts the number 16 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 748      | `mov r8d, 16`                                   | It puts the number 16 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 749      | `mov r9d, 20`                                   | It puts the number 20 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 750      | `mov dword [rsp+32], GOLD`                      | It copies the number `GOLD` (that is 0xFF32BEFA) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 751      | `call DrawText`                                 | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. |
| 752      | `movss xmm0, [Rest]`                            | It reads a float (4 bytes) from the memory at the place that is called `Rest` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 753      | `mulss xmm0, [Pixels]`                          | It multiplies `xmm0` by the number in memory at the place that is called `Pixels`. These are floats. The result stays in `xmm0`. No flag changes. |
| 754      | `cvttss2si r8d, xmm0`                           | It makes a whole number from the float, with everything behind the point cut off: it takes the number in `xmm0` and puts the result into `r8d`. No flag changes. |
| 755      | `mov ecx, 20`                                   | It puts the number 20 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 756      | `mov edx, 42`                                   | It puts the number 42 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 757      | `mov r9d, 4`                                    | It puts the number 4 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 758      | `mov dword [rsp+32], GOLD`                      | It copies the number `GOLD` (that is 0xFF32BEFA) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 759      | `call DrawRectangle`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 760      | `mov ebx, [Lives]`                              | It goes to the memory at the place that is called `Lives`, reads 4 bytes and copies them into `ebx`. The memory keeps its number. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 761      | `.Draw_Top_Next:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Top_Next`. |
| 762      | `dec ebx`                                       | It subtracts 1 from `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 763      | `js .Draw_Top_Pop_Registers`                    | It asks: was the result below 0? The flags know it: yes means SF is 1. If yes, the program goes on at `.Draw_Top_Pop_Registers`. If no, it simply goes on with the next line. |
| 764      | `imul eax, ebx, 24`                             | It multiplies the number in `ebx` by 24 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 765      | `mov ecx, 600`                                  | It puts the number 600 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 766      | `sub ecx, eax`                                  | It subtracts the number in `eax` from `ecx` (4 bytes). The difference stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 767      | `mov edx, 16`                                   | It puts the number 16 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 768      | `mov r8d, 16`                                   | It puts the number 16 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 769      | `mov r9d, 16`                                   | It puts the number 16 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 770      | `mov dword [rsp+32], GREEN`                     | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 771      | `call DrawRectangle`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 772      | `jmp .Draw_Top_Next`                            | It jumps to `.Draw_Top_Next`, always, without a question. The program goes on there. No flag changes. |
| 773      | `.Draw_Top_Pop_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Top_Pop_Registers`. |
| 774      | `add rsp, 48`                                   | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 775      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 776      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 786      | `main:`                                         | The function `main` begins here. What it does: Runs the game until somebody closes the window. |
| 787      | `.main_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 788      | `sub rsp, 56`                                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 789      | `mov ecx, WIDTH`                                | It puts the number `WIDTH` (that is 640) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 790      | `mov edx, HEIGHT`                               | It puts the number `HEIGHT` (that is 400) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 791      | `lea r8, [Title]`                               | It works out the address of `Title` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 792      | `call InitWindow`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. |
| 793      | `mov ecx, 60`                                   | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 794      | `call SetTargetFPS`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. |
| 795      | `.main_Next:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 796      | `call WindowShouldClose`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. |
| 797      | `test al, al`                                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 798      | `jnz .main_Close`                               | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 799      | `call BeginDrawing`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. |
| 800      | `mov ecx, NIGHT`                                | It puts the number `NIGHT` (that is 0xFF0E0C08) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 801      | `call ClearBackground`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. |
| 802      | `call Play`                                     | It calls the function `Play`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Play`. When `Play` is done, its `ret` comes back to the next line. What `Play` does: Does one step of the game. |
| 803      | `call Draw_Game`                                | It calls the function `Draw_Game`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Game`. When `Draw_Game` is done, its `ret` comes back to the next line. What `Draw_Game` does: Draws one picture of the game. |
| 804      | `call EndDrawing`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. |
| 805      | `jmp .main_Next`                                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 806      | `.main_Close:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 807      | `call CloseWindow`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. |
| 808      | `.main_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 809      | `xor eax, eax`                                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 810      | `add rsp, 56`                                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 811      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `clock` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK069
PS> nasm -f win64 clock.asm
PS> gcc clock.obj -o clock.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> gdb -q .\clock.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7b40e1a64 in main ()
(gdb) x/i $rip
=> 0x7ff7b40e1a64 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 69 clock
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 648, line 788: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a64 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b41cebf0     140701855443952        r8  0x6a1f90           6954896              * rip    0x7ff7b40e1a68     <main+4>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x69ad98           6925720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2c48516138b5     48689114593461         cs     0x33               51
  rdx 0x699c40           6921280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff7b40e1a64` and is now `0x7ff7b40e1a68`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 648, line 789: `mov ecx, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a68 <main+4>:    mov    ecx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b41cebf0     140701855443952        r8  0x6a1f90           6954896              * rip    0x7ff7b40e1a6d     <main+9>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x69ad98           6925720                eflags 0x206              [ PF IF ]
* rcx 0x280              640                    r10 0x2c48516138b5     48689114593461         cs     0x33               51
  rdx 0x699c40           6921280                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** It puts the number 640 (in hex `0x280`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x280`. `rip` was `0x7ff7b40e1a68` and is now `0x7ff7b40e1a6d`. The instruction is 5 bytes long (`b9 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 648, line 790: `mov edx, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a6d <main+9>:    mov    edx,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b41cebf0     140701855443952        r8  0x6a1f90           6954896              * rip    0x7ff7b40e1a72     <main+14>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x69ad98           6925720                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x2c48516138b5     48689114593461         cs     0x33               51
* rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** It puts the number 400 (in hex `0x190`) into `edx`. That fills 4 bytes. Before, `edx` held `0x699c40`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x699c40` and is now `0x190`. `rip` was `0x7ff7b40e1a6d` and is now `0x7ff7b40e1a72`. The instruction is 5 bytes long (`ba 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 648, line 791: `lea r8, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a72 <main+14>:    lea    r8,[rip+0xa0587]        # 0x7ff7b4182000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b41cebf0     140701855443952      * r8  0x7ff7b4182000     140701855129600      * rip    0x7ff7b40e1a79     <main+21>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x69ad98           6925720                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x2c48516138b5     48689114593461         cs     0x33               51
  rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b4182000` goes into `r8`. This is the address of `Title`.
- **Registers:**  `r8` was `0x6a1f90` and is now `0x7ff7b4182000`. `rip` was `0x7ff7b40e1a72` and is now `0x7ff7b40e1a79`. The instruction is 7 bytes long (`4c 8d 05 87 05 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 648, line 792: `call InitWindow`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a79 <main+21>:    call   0x7ff7b40e1ac0 <InitWindow>
(gdb) nexti
[New Thread 7804.0x9ec]
[New Thread 7804.0x2cec]
[New Thread 7804.0x6870]
[New Thread 7804.0x5914]
[Thread 7804.0x5914 exited with code 0]
[New Thread 7804.0x668c]
[New Thread 7804.0x5db4]
[New Thread 7804.0x1334]
[New Thread 7804.0x23f8]
[Thread 7804.0x1334 exited with code 0]
[Thread 7804.0x668c exited with code 1]
[New Thread 7804.0x194]
[New Thread 7804.0x58e0]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff7b40e1a7e     <main+26>
  rbx 0x7ff7b41ceab0     140701855443632      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x78dde6e5fd29f055 8709371129873690709  * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x2, 0x0, 0x80, 0x0, 0x80, 0x0, 0x1, 0x0}, v8_half = {0x2, 0x0, 0x80, 0x0, 0x80, 0x0, 0x1, 0x0}, v4_float = {0x2, 0x80, 0x80, 0x1}, v2_double = {0x8000000002, 0x100000080}, v16_int8 = {0x2, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x1, 0x0, 0x0, 0x0}, v8_int16 = {0x2, 0x0, 0x80, 0x0, 0x80, 0x0, 0x1, 0x0}, v4_int32 = {0x2, 0x80, 0x80, 0x1}, v2_int64 = {0x8000000002, 0x100000080}, uint128 = 0x1000000800000008000000002}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `InitWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7b41cebf0` and is now `0xf893a2eefb32555e`. `rcx` was `0x280` and is now `0x78dde6e5fd29f055`. `rdx` was `0x190` and is now `0x71c18690`. `r8` was `0x7ff7b4182000` and is now `0xe3830d20`. `r9` was `0x69ad98` and is now `0xbeeb8da01859f727`. `r10` was `0x2c48516138b5` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff7b40e1a79` and is now `0x7ff7b40e1a7e`. The instruction is 5 bytes long (`e8 42 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 648, line 793: `mov ecx, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a7e <main+26>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff7b40e1a83     <main+31>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xfd29f055`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x7ff7b40e1a7e` and is now `0x7ff7b40e1a83`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 648, line 794: `call SetTargetFPS`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a83 <main+31>:    call   0x7ff7b40e1bf8 <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff7b40e1a88     <main.main_Next>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** It calls a function that we did not write: `SetTargetFPS`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff7b40e1a83` and is now `0x7ff7b40e1a88`. The instruction is 5 bytes long (`e8 70 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 648, line 796: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a88 <main.main_Next>:    call   0x7ff7b40e1b35 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff7b40e1a8d     <main.main_Next+5>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x3c               60                   * r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `rip` was `0x7ff7b40e1a88` and is now `0x7ff7b40e1a8d`. The instruction is 5 bytes long (`e8 a8 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 648, line 797: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a8d <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff7b40e1a8f     <main.main_Next+7>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7b40e1a8d` and is now `0x7ff7b40e1a8f`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 648, line 798: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a8f <main.main_Next+7>:    jne    0x7ff7b40e1ab1 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff7b40e1a91     <main.main_Next+9>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1a8f` and is now `0x7ff7b40e1a91`. The instruction is 2 bytes long (`75 20`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 648, line 799: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a91 <main.main_Next+9>:    call   0x7ff7b40fb260 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd50           6290768              * r8  0x5ffcd0           6290640              * rip    0x7ff7b40e1a96     <main.main_Next+14>
  rbx 0x7ff7b41ceab0     140701855443632      * r9  0x7ff7b41c66b8     140701855409848      * eflags 0x206              [ PF IF ]
* rcx 0x5ffd50           6290768                r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd10           6290704              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `BeginDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5ffd50`. `rcx` was `0x3c` and is now `0x5ffd50`. `rdx` was `0x71c18690` and is now `0x5ffd10`. `r8` was `0xe3830d20` and is now `0x5ffcd0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff7b41c66b8`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff7b40e1a91` and is now `0x7ff7b40e1a96`. The instruction is 5 bytes long (`e8 ca 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 648, line 800: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a96 <main.main_Next+14>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd50           6290768                r8  0x5ffcd0           6290640              * rip    0x7ff7b40e1a9b     <main.main_Next+19>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x7ff7b41c66b8     140701855409848        eflags 0x206              [ PF IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd10           6290704                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7b41ceab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd50`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd50` and is now `0xff0e0c08`. `rip` was `0x7ff7b40e1a96` and is now `0x7ff7b40e1a9b`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 648, line 801: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a9b <main.main_Next+19>:    call   0x7ff7b40fb1f0 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1aa0     <main.main_Next+24>
  rbx 0x7ff7b41ceab0     140701855443632      * r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x5ffdf0           6290928              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff7b41ceab0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `ClearBackground`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffd50` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffdf0`. `rdx` was `0x5ffd10` and is now `0x0`. `r8` was `0x5ffcd0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff7b41c66b8` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff7b40e1a9b` and is now `0x7ff7b40e1aa0`. The instruction is 5 bytes long (`e8 50 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 648, line 802: `call Play`

*one step of the game*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1aa0 <main.main_Next+24>:    call   0x7ff7b40e17e9 <Play.Play_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e17e9     <Play.Play_Push_Reg…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b40e1aa5    0x00007ff700004100
0x5ffe58:    0x00007ff7b41ceab0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7b41ceab0    0x0000000000000001
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b40e1aa5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Play`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7b40e1aa0` and is now `0x7ff7b40e17e9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `a5 1a 0e b4 f7 7f 00 00`. As a number that is `0x7ff7b40e1aa5`.

#### Step 15 of 648, line 540: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e17e9 <Play.Play_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e17ed     <Play.Play_Push_Reg…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002e    0x00007ff7b40e1aa5
0x5ffe50:    0x00007ff700004100    0x00007ff7b41ceab0
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff7b40e17e9` and is now `0x7ff7b40e17ed`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 648, line 541: `cmp dword [State], PLAY`

*is the game running?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e17ed <Play.Play_Push_Registers+4>:    cmp    DWORD PTR [rip+0xa0987],0x1        # 0x7ff7b418217b <State>
(gdb) x/4xb 0x7ff7b418217b
0x7ff7b418217b <State>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e17f4     <Play.Play_Push_Reg…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002e    0x00007ff7b40e1aa5
0x5ffe50:    0x00007ff700004100    0x00007ff7b41ceab0
(gdb) x/4xb 0x7ff7b418217b
0x7ff7b418217b <State>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7b418217b`. That is the place that we call `State`. `cmp` compares the memory at `[State]`, which holds `0`, with the number `1`. Secretly it subtracts: 0 − 1 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e17ed` and is now `0x7ff7b40e17f4`. The instruction is 7 bytes long (`83 3d 87 09 0a 00 01`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b418217b` (`State`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 17 of 648, line 542: `je .Play_Run`

*yes, go there*

```text
(gdb) x/i $rip
=> 0x7ff7b40e17f4 <Play.Play_Push_Registers+11>:    je     0x7ff7b40e180b <Play.Play_Run>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e17f6     <Play.Play_Push_Reg…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002e    0x00007ff7b40e1aa5
0x5ffe50:    0x00007ff700004100    0x00007ff7b41ceab0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e17f4` and is now `0x7ff7b40e17f6`. The instruction is 2 bytes long (`74 15`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 648, line 543: `mov ecx, SPACE`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff7b40e17f6 <Play.Play_Push_Registers+13>:    mov    ecx,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e17fb     <Play.Play_Push_Reg…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x20               32                     r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002e    0x00007ff7b40e1aa5
0x5ffe50:    0x00007ff700004100    0x00007ff7b41ceab0
```

- **What:** It puts the number 32 (in hex `0x20`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdf0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdf0` and is now `0x20`. `rip` was `0x7ff7b40e17f6` and is now `0x7ff7b40e17fb`. The instruction is 5 bytes long (`b9 20 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 648, line 544: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e17fb <Play.Play_Push_Registers+18>:    call   0x7ff7b40e1bb4 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1800     <Play.Play_Push_Reg…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                   * r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                    * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002e    0x00007ff7b40e1aa5
0x5ffe50:    0x00007ff700004100    0x00007ff7b41ceab0
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x7ff7b4182350`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff7b40e17fb` and is now `0x7ff7b40e1800`. The instruction is 5 bytes long (`e8 b4 03 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 648, line 545: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1800 <Play.Play_Push_Registers+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1802     <Play.Play_Push_Reg…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002e    0x00007ff7b40e1aa5
0x5ffe50:    0x00007ff700004100    0x00007ff7b41ceab0
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7b40e1800` and is now `0x7ff7b40e1802`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 648, line 546: `jz .Play_Pop_Registers`

*yes, wait*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1802 <Play.Play_Push_Registers+25>:    je     0x7ff7b40e1849 <Play.Play_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1849     <Play.Play_Pop_Regi…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002e    0x00007ff7b40e1aa5
0x5ffe50:    0x00007ff700004100    0x00007ff7b41ceab0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Play_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7b40e1802` and is now `0x7ff7b40e1849`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 648, line 562: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1849 <Play.Play_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e184d     <Play.Play_Pop_Regi…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b40e1aa5    0x00007ff700004100
0x5ffe58:    0x00007ff7b41ceab0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7b41ceab0    0x0000000000000001
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7b40e1849` and is now `0x7ff7b40e184d`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 648, line 563: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b40e184d <Play.Play_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1aa5     <main.main_Next+29>
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff7b41ceab0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
0x5ffe80:    0x0000000000000001    0x00007ff7b40e10c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b40e1aa5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7b40e184d` and is now `0x7ff7b40e1aa5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `a5 1a 0e b4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 648, line 803: `call Draw_Game`

*one picture*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1aa5 <main.main_Next+29>:    call   0x7ff7b40e192a <Draw_Game.Draw_Game_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e192a     <Draw_Game.Draw_Gam…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7b40e1aaa    0x00007ff700004100
0x5ffe58:    0x00007ff7b41ceab0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7b41ceab0    0x0000000000000001
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b40e1aaa`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Game`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7b40e1aa5` and is now `0x7ff7b40e192a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `aa 1a 0e b4 f7 7f 00 00`. As a number that is `0x7ff7b40e1aaa`.

#### Step 25 of 648, line 692: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e192a <Draw_Game.Draw_Game_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e192b     <Draw_Game.Draw_Gam…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff7b41ceab0    0x00007ff7b40e1aaa
0x5ffe50:    0x00007ff700004100    0x00007ff7b41ceab0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b41ceab0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number `0x7ff7b41ceab0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff7b40e192a` and is now `0x7ff7b40e192b`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b0 ea 1c b4 f7 7f 00 00`. As a number that is `0x7ff7b41ceab0`.

#### Step 26 of 648, line 693: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e192b <Draw_Game.Draw_Game_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e192d     <Draw_Game.Draw_Gam…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000001    0x00007ff7b41ceab0
0x5ffe48:    0x00007ff7b40e1aaa    0x00007ff700004100
0x5ffe58:    0x00007ff7b41ceab0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe40` becomes `0x5ffe38`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff7b40e192b` and is now `0x7ff7b40e192d`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 27 of 648, line 694: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e192d <Draw_Game.Draw_Game_Push_Registers+3>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1931     <Draw_Game.Draw_Gam…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x0000000000000001
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 56 = 6290944 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe00`. `rip` was `0x7ff7b40e192d` and is now `0x7ff7b40e1931`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 648, line 695: `call Draw_Map`

*draw all tiles*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1931 <Draw_Game.Draw_Game_Push_Registers+7>:    call   0x7ff7b40e184e <Draw_Map.Draw_Map_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e184e     <Draw_Map.Draw_Map_…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff7b40e1936    0x0000000000000000
0x5ffe08:    0x0000000000000000    0x000000000404bfc0
0x5ffe18:    0x00007ff7b40e1800    0x000000000407d710
0x5ffe28:    0x0000000000000001    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b40e1936`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Map`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffdf8`. `rip` was `0x7ff7b40e1931` and is now `0x7ff7b40e184e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf8`, holds `36 19 0e b4 f7 7f 00 00`. As a number that is `0x7ff7b40e1936`.

#### Step 29 of 648, line 575: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e184e <Draw_Map.Draw_Map_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e184f     <Draw_Map.Draw_Map_…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdf8` becomes `0x5ffdf0`. Then the number `0x7ff7b41ceab0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffdf0`. `rip` was `0x7ff7b40e184e` and is now `0x7ff7b40e184f`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf0`, holds `b0 ea 1c b4 f7 7f 00 00`. As a number that is `0x7ff7b41ceab0`.

#### Step 30 of 648, line 576: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e184f <Draw_Map.Draw_Map_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1853     <Draw_Map.Draw_Map_…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6290928 (in hex `0x5ffdf0`). The processor calculates 6290928 − 32 = 6290896 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdf0` and is now `0x5ffdd0`. `rip` was `0x7ff7b40e184f` and is now `0x7ff7b40e1853`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 648, line 577: `xor ebx, ebx`

*begin with tile 0*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1853 <Draw_Map.Draw_Map_Push_Registers+5>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1855     <Draw_Map.Draw_Map_…
* rbx 0x0                0                      r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0xb41ceab0`.
- **Registers:**  `rbx` was `0x7ff7b41ceab0` and is now `0x0`. `rip` was `0x7ff7b40e1853` and is now `0x7ff7b40e1855`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 648, line 579: `mov ecx, ebx`

*load the number of the tile*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1855 <Draw_Map.Draw_Map_Next>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1857     <Draw_Map.Draw_Map_…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0`. Before, `ecx` held 32 (in hex `0x20`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x20` and is now `0x0`. `rip` was `0x7ff7b40e1855` and is now `0x7ff7b40e1857`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 648, line 580: `call Draw_Tile`

*draw it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1857 <Draw_Map.Draw_Map_Next+2>:    call   0x7ff7b40e186c <Draw_Tile.Draw_Tile_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e186c     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41ceab0
0x5ffdf8:    0x00007ff7b40e1936    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b40e185c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Tile`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdc8`. `rip` was `0x7ff7b40e1857` and is now `0x7ff7b40e186c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdc8`, holds `5c 18 0e b4 f7 7f 00 00`. As a number that is `0x7ff7b40e185c`.

#### Step 34 of 648, line 599: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e186c <Draw_Tile.Draw_Tile_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1870     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `rsp` held 6290888 (in hex `0x5ffdc8`). The processor calculates 6290888 − 56 = 6290832 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffd90`. `rip` was `0x7ff7b40e186c` and is now `0x7ff7b40e1870`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 35 of 648, line 600: `mov eax, ecx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1870 <Draw_Tile.Draw_Tile_Push_Registers+4>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1872     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ff7b4182350     140701855130448        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b40e1870` and is now `0x7ff7b40e1872`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 648, line 601: `lea r10, [Map]`

*load address of the map*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1872 <Draw_Tile.Draw_Tile_Push_Registers+6>:    lea    r10,[rip+0xe17b7]        # 0x7ff7b41c3030 <Map>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1879     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                    * r10 0x7ff7b41c3030     140701855395888        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b41c3030` goes into `r10`.
- **Registers:**  `r10` was `0x7ff7b4182350` and is now `0x7ff7b41c3030`. `rip` was `0x7ff7b40e1872` and is now `0x7ff7b40e1879`. The instruction is 7 bytes long (`4c 8d 15 b7 17 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 648, line 602: `movzx r10d, byte [r10+rax]`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1879 <Draw_Tile.Draw_Tile_Push_Registers+13>:    movzx  r10d,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x7ff7b41c3030
0x7ff7b41c3030 <Map>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e187e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                    * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
(gdb) x/1xb 0x7ff7b41c3030
0x7ff7b41c3030 <Map>:    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff7b41c3030` and `rax` holds `0`. It calculates `r10+rax` and gets `0x7ff7b41c3030`. It takes the small number `0` from the memory at `[r10+rax]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0x7ff7b41c3030` and is now `0x0`. `rip` was `0x7ff7b40e1879` and is now `0x7ff7b40e187e`. The instruction is 5 bytes long (`45 0f b6 14 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41c3030`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 38 of 648, line 603: `lea r11, [Looks]`

*begin with the first look*

```text
(gdb) x/i $rip
=> 0x7ff7b40e187e <Draw_Tile.Draw_Tile_Push_Registers+18>:    lea    r11,[rip+0xa0860]        # 0x7ff7b41820e5 <Looks>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1885     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff7b41820e5     140701855129829        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b41820e5` goes into `r11`. This is the address of `Looks`.
- **Registers:**  `r11` was `0x1` and is now `0x7ff7b41820e5`. `rip` was `0x7ff7b40e187e` and is now `0x7ff7b40e1885`. The instruction is 7 bytes long (`4c 8d 1d 60 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 648, line 605: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff7b41820e5
0x7ff7b41820e5 <Looks>:    0x23    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1888     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820e5     140701855129829        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
(gdb) x/4xb 0x7ff7b41820e5
0x7ff7b41820e5 <Looks>:    0x23    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff7b41820e5`. That is the address: `0x7ff7b41820e5`. That is the place that we call `Looks`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 35 (in hex `0x23`). Secretly it subtracts: 0 − 35 = -35. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1885` and is now `0x7ff7b40e1888`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41820e5` (`Looks`): `23 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 35 (in hex `0x23`).

#### Step 40 of 648, line 606: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1888 <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff7b40e189c <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188a     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820e5     140701855129829        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1888` and is now `0x7ff7b40e188a`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 648, line 607: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188a <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x212              [ AF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `r11` held `0x7ff7b41820e5`. The processor calculates 0x7ff7b41820e5 + 12 = 0x7ff7b41820f1 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff7b41820e5` and is now `0x7ff7b41820f1`. `rip` was `0x7ff7b40e188a` and is now `0x7ff7b40e188e`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 648, line 608: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188e <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa0880]        # 0x7ff7b4182115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1895     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x212              [ AF IF ]
* rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b4182115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff7b4182115`. `rip` was `0x7ff7b40e188e` and is now `0x7ff7b40e1895`. The instruction is 7 bytes long (`48 8d 0d 80 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 648, line 609: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1895 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1898     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `cmp` compares `r11`, which holds `0x7ff7b41820f1`, with `rcx`, which holds `0x7ff7b4182115`. Secretly it subtracts: 0x7ff7b41820f1 − 0x7ff7b4182115 = -36. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1895` and is now `0x7ff7b40e1898`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 648, line 610: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1898 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1885     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b40e1898` and is now `0x7ff7b40e1885`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 648, line 605: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff7b41820f1
0x7ff7b41820f1 <Looks+12>:    0x6f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1888     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
(gdb) x/4xb 0x7ff7b41820f1
0x7ff7b41820f1 <Looks+12>:    0x6f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff7b41820f1`. That is the address: `0x7ff7b41820f1`. That is the place that we call `Looks+12`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 111 (in hex `0x6f`). Secretly it subtracts: 0 − 111 = -111. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1885` and is now `0x7ff7b40e1888`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41820f1` (`Looks+12`): `6f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 111 (in hex `0x6f`).

#### Step 46 of 648, line 606: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1888 <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff7b40e189c <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188a     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1888` and is now `0x7ff7b40e188a`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 648, line 607: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188a <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `r11` held `0x7ff7b41820f1`. The processor calculates 0x7ff7b41820f1 + 12 = 0x7ff7b41820fd and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff7b41820f1` and is now `0x7ff7b41820fd`. `rip` was `0x7ff7b40e188a` and is now `0x7ff7b40e188e`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 648, line 608: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188e <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa0880]        # 0x7ff7b4182115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1895     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b4182115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff7b40e188e` and is now `0x7ff7b40e1895`. The instruction is 7 bytes long (`48 8d 0d 80 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 648, line 609: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1895 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1898     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `cmp` compares `r11`, which holds `0x7ff7b41820fd`, with `rcx`, which holds `0x7ff7b4182115`. Secretly it subtracts: 0x7ff7b41820fd − 0x7ff7b4182115 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1895` and is now `0x7ff7b40e1898`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 648, line 610: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1898 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1885     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b40e1898` and is now `0x7ff7b40e1885`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 648, line 605: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff7b41820fd
0x7ff7b41820fd <Looks+24>:    0x45    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1888     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
(gdb) x/4xb 0x7ff7b41820fd
0x7ff7b41820fd <Looks+24>:    0x45    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff7b41820fd`. That is the address: `0x7ff7b41820fd`. That is the place that we call `Looks+24`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 69 (in hex `0x45`). Secretly it subtracts: 0 − 69 = -69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1885` and is now `0x7ff7b40e1888`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41820fd` (`Looks+24`): `45 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 69 (in hex `0x45`).

#### Step 52 of 648, line 606: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1888 <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff7b40e189c <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188a     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1888` and is now `0x7ff7b40e188a`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 648, line 607: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188a <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `r11` held `0x7ff7b41820fd`. The processor calculates 0x7ff7b41820fd + 12 = 0x7ff7b4182109 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff7b41820fd` and is now `0x7ff7b4182109`. `rip` was `0x7ff7b40e188a` and is now `0x7ff7b40e188e`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 648, line 608: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188e <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa0880]        # 0x7ff7b4182115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1895     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b4182115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff7b40e188e` and is now `0x7ff7b40e1895`. The instruction is 7 bytes long (`48 8d 0d 80 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 648, line 609: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1895 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1898     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `cmp` compares `r11`, which holds `0x7ff7b4182109`, with `rcx`, which holds `0x7ff7b4182115`. Secretly it subtracts: 0x7ff7b4182109 − 0x7ff7b4182115 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1895` and is now `0x7ff7b40e1898`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 648, line 610: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1898 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1885     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x283              [ CF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b40e1898` and is now `0x7ff7b40e1885`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 648, line 605: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff7b4182109
0x7ff7b4182109 <Looks+36>:    0x4f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1888     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
(gdb) x/4xb 0x7ff7b4182109
0x7ff7b4182109 <Looks+36>:    0x4f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff7b4182109`. That is the address: `0x7ff7b4182109`. That is the place that we call `Looks+36`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 79 (in hex `0x4f`). Secretly it subtracts: 0 − 79 = -79. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1885` and is now `0x7ff7b40e1888`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b4182109` (`Looks+36`): `4f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 79 (in hex `0x4f`).

#### Step 58 of 648, line 606: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1888 <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff7b40e189c <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188a     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1888` and is now `0x7ff7b40e188a`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 648, line 607: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188a <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x212              [ AF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `r11` held `0x7ff7b4182109`. The processor calculates 0x7ff7b4182109 + 12 = 0x7ff7b4182115 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff7b4182109` and is now `0x7ff7b4182115`. `rip` was `0x7ff7b40e188a` and is now `0x7ff7b40e188e`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 648, line 608: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188e <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa0880]        # 0x7ff7b4182115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1895     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x212              [ AF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b4182115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff7b40e188e` and is now `0x7ff7b40e1895`. The instruction is 7 bytes long (`48 8d 0d 80 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 648, line 609: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1895 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1898     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `cmp` compares `r11`, which holds `0x7ff7b4182115`, with `rcx`, which holds `0x7ff7b4182115`. Secretly it subtracts: 0x7ff7b4182115 − 0x7ff7b4182115 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1895` and is now `0x7ff7b40e1898`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 648, line 610: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1898 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e189a     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1898` and is now `0x7ff7b40e189a`. The instruction is 2 bytes long (`72 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 648, line 611: `jmp .Draw_Tile_Pop_Registers`

*this letter is not drawn*

```text
(gdb) x/i $rip
=> 0x7ff7b40e189a <Draw_Tile.Draw_Tile_Search+21>:    jmp    0x7ff7b40e18d7 <Draw_Tile.Draw_Tile_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e18d7     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** This jump asks nothing. It always goes to `.Draw_Tile_Pop_Registers`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7b40e189a` and is now `0x7ff7b40e18d7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 648, line 631: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e18d7 <Draw_Tile.Draw_Tile_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e18db     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41ceab0
0x5ffdf8:    0x00007ff7b40e1936    0x0000000000000000
```

- **What:** `rsp` held 6290832 (in hex `0x5ffd90`). The processor calculates 6290832 + 56 = 6290888 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffd90` and is now `0x5ffdc8`. `rip` was `0x7ff7b40e18d7` and is now `0x7ff7b40e18db`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 65 of 648, line 632: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b40e18db <Draw_Tile.Draw_Tile_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e185c     <Draw_Map.Draw_Map_…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b40e185c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffdd0`. `rip` was `0x7ff7b40e18db` and is now `0x7ff7b40e185c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdc8`. There stood `5c 18 0e b4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 66 of 648, line 581: `inc ebx`

*go to the next tile*

```text
(gdb) x/i $rip
=> 0x7ff7b40e185c <Draw_Map.Draw_Map_Next+7>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e185e     <Draw_Map.Draw_Map_…
* rbx 0x1                1                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff7b40e185c` and is now `0x7ff7b40e185e`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 648, line 582: `cmp ebx, COLUMNS*ROWS`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7b40e185e <Draw_Map.Draw_Map_Next+9>:    cmp    ebx,0xdc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1864     <Draw_Map.Draw_Map_…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number 220 (in hex `0xdc`). Secretly it subtracts: 1 − 220 = -219. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e185e` and is now `0x7ff7b40e1864`. The instruction is 6 bytes long (`81 fb dc 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 648, line 583: `jl .Draw_Map_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1864 <Draw_Map.Draw_Map_Next+15>:    jl     0x7ff7b40e1855 <Draw_Map.Draw_Map_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1855     <Draw_Map.Draw_Map_…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Map_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b40e1864` and is now `0x7ff7b40e1855`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 648, line 579: `mov ecx, ebx`

*load the number of the tile*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1855 <Draw_Map.Draw_Map_Next>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1857     <Draw_Map.Draw_Map_…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
* rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `1`. Before, `ecx` held `0xb4182115`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff7b4182115` and is now `0x1`. `rip` was `0x7ff7b40e1855` and is now `0x7ff7b40e1857`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 648, line 580: `call Draw_Tile`

*draw it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1857 <Draw_Map.Draw_Map_Next+2>:    call   0x7ff7b40e186c <Draw_Tile.Draw_Tile_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e186c     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41ceab0
0x5ffdf8:    0x00007ff7b40e1936    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b40e185c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Tile`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdc8`. `rip` was `0x7ff7b40e1857` and is now `0x7ff7b40e186c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdc8`, holds `5c 18 0e b4 f7 7f 00 00`. As a number that is `0x7ff7b40e185c`.

#### Step 71 of 648, line 599: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e186c <Draw_Tile.Draw_Tile_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1870     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `rsp` held 6290888 (in hex `0x5ffdc8`). The processor calculates 6290888 − 56 = 6290832 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffd90`. `rip` was `0x7ff7b40e186c` and is now `0x7ff7b40e1870`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 72 of 648, line 600: `mov eax, ecx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1870 <Draw_Tile.Draw_Tile_Push_Registers+4>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1872     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `1`. Before, `eax` held `0`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7b40e1870` and is now `0x7ff7b40e1872`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 648, line 601: `lea r10, [Map]`

*load address of the map*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1872 <Draw_Tile.Draw_Tile_Push_Registers+6>:    lea    r10,[rip+0xe17b7]        # 0x7ff7b41c3030 <Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1879     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0x7ff7b41c3030     140701855395888        cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b41c3030` goes into `r10`.
- **Registers:**  `r10` was `0x0` and is now `0x7ff7b41c3030`. `rip` was `0x7ff7b40e1872` and is now `0x7ff7b40e1879`. The instruction is 7 bytes long (`4c 8d 15 b7 17 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 648, line 602: `movzx r10d, byte [r10+rax]`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1879 <Draw_Tile.Draw_Tile_Push_Registers+13>:    movzx  r10d,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x7ff7b41c3031
0x7ff7b41c3031 <Map+1>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e187e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
(gdb) x/1xb 0x7ff7b41c3031
0x7ff7b41c3031 <Map+1>:    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff7b41c3030` and `rax` holds `1`. It calculates `r10+rax` and gets `0x7ff7b41c3031`. It takes the small number `0` from the memory at `[r10+rax]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0x7ff7b41c3030` and is now `0x0`. `rip` was `0x7ff7b40e1879` and is now `0x7ff7b40e187e`. The instruction is 5 bytes long (`45 0f b6 14 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41c3031`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 75 of 648, line 603: `lea r11, [Looks]`

*begin with the first look*

```text
(gdb) x/i $rip
=> 0x7ff7b40e187e <Draw_Tile.Draw_Tile_Push_Registers+18>:    lea    r11,[rip+0xa0860]        # 0x7ff7b41820e5 <Looks>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1885     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff7b41820e5     140701855129829        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b41820e5` goes into `r11`. This is the address of `Looks`.
- **Registers:**  `r11` was `0x7ff7b4182115` and is now `0x7ff7b41820e5`. `rip` was `0x7ff7b40e187e` and is now `0x7ff7b40e1885`. The instruction is 7 bytes long (`4c 8d 1d 60 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 648, line 605: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff7b41820e5
0x7ff7b41820e5 <Looks>:    0x23    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1888     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820e5     140701855129829        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
(gdb) x/4xb 0x7ff7b41820e5
0x7ff7b41820e5 <Looks>:    0x23    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff7b41820e5`. That is the address: `0x7ff7b41820e5`. That is the place that we call `Looks`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 35 (in hex `0x23`). Secretly it subtracts: 0 − 35 = -35. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1885` and is now `0x7ff7b40e1888`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41820e5` (`Looks`): `23 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 35 (in hex `0x23`).

#### Step 77 of 648, line 606: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1888 <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff7b40e189c <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188a     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820e5     140701855129829        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1888` and is now `0x7ff7b40e188a`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 648, line 607: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188a <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x212              [ AF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `r11` held `0x7ff7b41820e5`. The processor calculates 0x7ff7b41820e5 + 12 = 0x7ff7b41820f1 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff7b41820e5` and is now `0x7ff7b41820f1`. `rip` was `0x7ff7b40e188a` and is now `0x7ff7b40e188e`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 648, line 608: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188e <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa0880]        # 0x7ff7b4182115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1895     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x212              [ AF IF ]
* rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b4182115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7b4182115`. `rip` was `0x7ff7b40e188e` and is now `0x7ff7b40e1895`. The instruction is 7 bytes long (`48 8d 0d 80 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 648, line 609: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1895 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1898     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `cmp` compares `r11`, which holds `0x7ff7b41820f1`, with `rcx`, which holds `0x7ff7b4182115`. Secretly it subtracts: 0x7ff7b41820f1 − 0x7ff7b4182115 = -36. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1895` and is now `0x7ff7b40e1898`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 648, line 610: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1898 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1885     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b40e1898` and is now `0x7ff7b40e1885`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 648, line 605: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff7b41820f1
0x7ff7b41820f1 <Looks+12>:    0x6f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1888     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
(gdb) x/4xb 0x7ff7b41820f1
0x7ff7b41820f1 <Looks+12>:    0x6f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff7b41820f1`. That is the address: `0x7ff7b41820f1`. That is the place that we call `Looks+12`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 111 (in hex `0x6f`). Secretly it subtracts: 0 − 111 = -111. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1885` and is now `0x7ff7b40e1888`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41820f1` (`Looks+12`): `6f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 111 (in hex `0x6f`).

#### Step 83 of 648, line 606: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1888 <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff7b40e189c <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188a     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820f1     140701855129841        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1888` and is now `0x7ff7b40e188a`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 648, line 607: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188a <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `r11` held `0x7ff7b41820f1`. The processor calculates 0x7ff7b41820f1 + 12 = 0x7ff7b41820fd and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff7b41820f1` and is now `0x7ff7b41820fd`. `rip` was `0x7ff7b40e188a` and is now `0x7ff7b40e188e`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 648, line 608: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188e <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa0880]        # 0x7ff7b4182115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1895     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b4182115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff7b40e188e` and is now `0x7ff7b40e1895`. The instruction is 7 bytes long (`48 8d 0d 80 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 648, line 609: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1895 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1898     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `cmp` compares `r11`, which holds `0x7ff7b41820fd`, with `rcx`, which holds `0x7ff7b4182115`. Secretly it subtracts: 0x7ff7b41820fd − 0x7ff7b4182115 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1895` and is now `0x7ff7b40e1898`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 648, line 610: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1898 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1885     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b40e1898` and is now `0x7ff7b40e1885`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 648, line 605: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff7b41820fd
0x7ff7b41820fd <Looks+24>:    0x45    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1888     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
(gdb) x/4xb 0x7ff7b41820fd
0x7ff7b41820fd <Looks+24>:    0x45    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff7b41820fd`. That is the address: `0x7ff7b41820fd`. That is the place that we call `Looks+24`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 69 (in hex `0x45`). Secretly it subtracts: 0 − 69 = -69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1885` and is now `0x7ff7b40e1888`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41820fd` (`Looks+24`): `45 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 69 (in hex `0x45`).

#### Step 89 of 648, line 606: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1888 <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff7b40e189c <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188a     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b41820fd     140701855129853        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1888` and is now `0x7ff7b40e188a`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 648, line 607: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188a <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `r11` held `0x7ff7b41820fd`. The processor calculates 0x7ff7b41820fd + 12 = 0x7ff7b4182109 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff7b41820fd` and is now `0x7ff7b4182109`. `rip` was `0x7ff7b40e188a` and is now `0x7ff7b40e188e`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 648, line 608: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188e <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa0880]        # 0x7ff7b4182115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1895     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b4182115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff7b40e188e` and is now `0x7ff7b40e1895`. The instruction is 7 bytes long (`48 8d 0d 80 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 648, line 609: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1895 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1898     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `cmp` compares `r11`, which holds `0x7ff7b4182109`, with `rcx`, which holds `0x7ff7b4182115`. Secretly it subtracts: 0x7ff7b4182109 − 0x7ff7b4182115 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1895` and is now `0x7ff7b40e1898`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 648, line 610: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1898 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1885     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x283              [ CF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b40e1898` and is now `0x7ff7b40e1885`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 648, line 605: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff7b4182109
0x7ff7b4182109 <Looks+36>:    0x4f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1888     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
(gdb) x/4xb 0x7ff7b4182109
0x7ff7b4182109 <Looks+36>:    0x4f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff7b4182109`. That is the address: `0x7ff7b4182109`. That is the place that we call `Looks+36`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 79 (in hex `0x4f`). Secretly it subtracts: 0 − 79 = -79. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1885` and is now `0x7ff7b40e1888`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b4182109` (`Looks+36`): `4f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 79 (in hex `0x4f`).

#### Step 95 of 648, line 606: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1888 <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff7b40e189c <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188a     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182109     140701855129865        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1888` and is now `0x7ff7b40e188a`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 648, line 607: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188a <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e188e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x212              [ AF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `r11` held `0x7ff7b4182109`. The processor calculates 0x7ff7b4182109 + 12 = 0x7ff7b4182115 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff7b4182109` and is now `0x7ff7b4182115`. `rip` was `0x7ff7b40e188a` and is now `0x7ff7b40e188e`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 648, line 608: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff7b40e188e <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa0880]        # 0x7ff7b4182115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1895     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x212              [ AF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b4182115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff7b40e188e` and is now `0x7ff7b40e1895`. The instruction is 7 bytes long (`48 8d 0d 80 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 648, line 609: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1895 <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1898     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** `cmp` compares `r11`, which holds `0x7ff7b4182115`, with `rcx`, which holds `0x7ff7b4182115`. Secretly it subtracts: 0x7ff7b4182115 − 0x7ff7b4182115 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1895` and is now `0x7ff7b40e1898`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 648, line 610: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1898 <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff7b40e1885 <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e189a     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7b40e1898` and is now `0x7ff7b40e189a`. The instruction is 2 bytes long (`72 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 648, line 611: `jmp .Draw_Tile_Pop_Registers`

*this letter is not drawn*

```text
(gdb) x/i $rip
=> 0x7ff7b40e189a <Draw_Tile.Draw_Tile_Search+21>:    jmp    0x7ff7b40e18d7 <Draw_Tile.Draw_Tile_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e18d7     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff7b41ceab8    0x0000000000000000
0x5ffdb0:    0x000000000407d710    0x0000000000000001
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
```

- **What:** This jump asks nothing. It always goes to `.Draw_Tile_Pop_Registers`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7b40e189a` and is now `0x7ff7b40e18d7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 648, line 631: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e18d7 <Draw_Tile.Draw_Tile_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e18db     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41ceab0
0x5ffdf8:    0x00007ff7b40e1936    0x0000000000000000
```

- **What:** `rsp` held 6290832 (in hex `0x5ffd90`). The processor calculates 6290832 + 56 = 6290888 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffd90` and is now `0x5ffdc8`. `rip` was `0x7ff7b40e18d7` and is now `0x7ff7b40e18db`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 102 of 648, line 632: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b40e18db <Draw_Tile.Draw_Tile_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e185c     <Draw_Map.Draw_Map_…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b40e185c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffdd0`. `rip` was `0x7ff7b40e18db` and is now `0x7ff7b40e185c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdc8`. There stood `5c 18 0e b4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 103 of 648, line 581: `inc ebx`

*go to the next tile*

```text
(gdb) x/i $rip
=> 0x7ff7b40e185c <Draw_Map.Draw_Map_Next+7>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e185e     <Draw_Map.Draw_Map_…
* rbx 0x2                2                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff7b40e185c` and is now `0x7ff7b40e185e`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 648, line 582: `cmp ebx, COLUMNS*ROWS`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7b40e185e <Draw_Map.Draw_Map_Next+9>:    cmp    ebx,0xdc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1864     <Draw_Map.Draw_Map_…
  rbx 0x2                2                      r9  0x10000            65536                * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 220 (in hex `0xdc`). Secretly it subtracts: 2 − 220 = -218. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e185e` and is now `0x7ff7b40e1864`. The instruction is 6 bytes long (`81 fb dc 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 648, line 583: `jl .Draw_Map_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1864 <Draw_Map.Draw_Map_Next+15>:    jl     0x7ff7b40e1855 <Draw_Map.Draw_Map_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1855     <Draw_Map.Draw_Map_…
  rbx 0x2                2                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Map_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b40e1864` and is now `0x7ff7b40e1855`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-510
(gdb) continue
```

#### Step 106 of 648, line 585: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1866 <Draw_Map.Draw_Map_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e186a     <Draw_Map.Draw_Map_…
  rbx 0xdc               220                    r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x00007ff7b41ceab0    0x00007ff7b40e1936
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
```

- **What:** `rsp` held 6290896 (in hex `0x5ffdd0`). The processor calculates 6290896 + 32 = 6290928 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdf0`. `rip` was `0x7ff7b40e1866` and is now `0x7ff7b40e186a`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 107 of 648, line 586: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e186a <Draw_Map.Draw_Map_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e186b     <Draw_Map.Draw_Map_…
* rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff7b40e1936    0x0000000000000000
0x5ffe08:    0x0000000000000000    0x000000000404bfc0
0x5ffe18:    0x00007ff7b40e1800    0x000000000407d710
0x5ffe28:    0x0000000000000001    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7b41ceab0`. Then `rsp` becomes 8 larger: `0x5ffdf0` becomes `0x5ffdf8`.
- **Registers:**  `rbx` was `0xdc` and is now `0x7ff7b41ceab0`. `rsp` was `0x5ffdf0` and is now `0x5ffdf8`. `rip` was `0x7ff7b40e186a` and is now `0x7ff7b40e186b`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf0`. There stood `b0 ea 1c b4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 108 of 648, line 587: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b40e186b <Draw_Map.Draw_Map_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1936     <Draw_Game.Draw_Gam…
  rbx 0x7ff7b41ceab0     140701855443632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x0000000000000001
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b40e1936`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffe00`. `rip` was `0x7ff7b40e186b` and is now `0x7ff7b40e1936`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf8`. There stood `36 19 0e b4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 109 of 648, line 696: `lea rbx, [Guards]`

*begin with the first guard*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1936 <Draw_Game.Draw_Game_Push_Registers+12>:    lea    rbx,[rip+0xe17f3]        # 0x7ff7b41c3130 <Guards>
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e193d     <Draw_Game.Draw_Gam…
* rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x0000000000000001
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b41c3130` goes into `rbx`.
- **Registers:**  `rbx` was `0x7ff7b41ceab0` and is now `0x7ff7b41c3130`. `rip` was `0x7ff7b40e1936` and is now `0x7ff7b40e193d`. The instruction is 7 bytes long (`48 8d 1d f3 17 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 648, line 697: `mov r12d, [Guard_Count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff7b40e193d <Draw_Game.Draw_Game_Push_Registers+19>:    mov    r12d,DWORD PTR [rip+0xe186c]        # 0x7ff7b41c31b0 <Guard_Count>
(gdb) x/4xb 0x7ff7b41c31b0
0x7ff7b41c31b0 <Guard_Count>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1944     <Draw_Game.Draw_Gam…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x0000000000000001
(gdb) x/4xb 0x7ff7b41c31b0
0x7ff7b41c31b0 <Guard_Count>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7b41c31b0`. It copies 4 bytes from the memory at `[Guard_Count]` into `r12d`. The number is `0`. Before, `r12d` held `1`. That old number is gone now. The memory at `[Guard_Count]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff7b40e193d` and is now `0x7ff7b40e1944`. The instruction is 7 bytes long (`44 8b 25 6c 18 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41c31b0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 111 of 648, line 699: `cmp r12d, 0`

*is one left?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1944 <Draw_Game.Draw_Game_Guard>:    cmp    r12d,0x0
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1948     <Draw_Game.Draw_Gam…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x0000000000000001
```

- **What:** `cmp` compares `r12d`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1944` and is now `0x7ff7b40e1948`. The instruction is 4 bytes long (`41 83 fc 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 648, line 700: `je .Draw_Game_Player`

*no, go on*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1948 <Draw_Game.Draw_Game_Guard+4>:    je     0x7ff7b40e1960 <Draw_Game.Draw_Game_Player>
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1960     <Draw_Game.Draw_Gam…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x0000000000000001
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Game_Player`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7b40e1948` and is now `0x7ff7b40e1960`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 648, line 708: `cmp dword [State], TITLE`

*is this only the title?*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1960 <Draw_Game.Draw_Game_Player>:    cmp    DWORD PTR [rip+0xa0814],0x0        # 0x7ff7b418217b <State>
(gdb) x/4xb 0x7ff7b418217b
0x7ff7b418217b <State>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1967     <Draw_Game.Draw_Gam…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x0000000000000001
(gdb) x/4xb 0x7ff7b418217b
0x7ff7b418217b <State>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7b418217b`. That is the place that we call `State`. `cmp` compares the memory at `[State]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b40e1960` and is now `0x7ff7b40e1967`. The instruction is 7 bytes long (`83 3d 14 08 0a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b418217b` (`State`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 114 of 648, line 709: `je .Draw_Game_Text`

*yes, there is no player*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1967 <Draw_Game.Draw_Game_Player+7>:    je     0x7ff7b40e197a <Draw_Game.Draw_Game_Text>
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e197a     <Draw_Game.Draw_Gam…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x0000000000000001
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Game_Text`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7b40e1967` and is now `0x7ff7b40e197a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 648, line 714: `call Draw_Top`

*draw points and lives*

```text
(gdb) x/i $rip
=> 0x7ff7b40e197a <Draw_Game.Draw_Game_Text>:    call   0x7ff7b40e19bc <Draw_Top.Draw_Top_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e19bc     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff7b40e197f    0x0000000000000000
0x5ffe08:    0x0000000000000000    0x000000000404bfc0
0x5ffe18:    0x00007ff7b40e1800    0x000000000407d710
0x5ffe28:    0x0000000000000001    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b40e197f`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Top`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffdf8`. `rip` was `0x7ff7b40e197a` and is now `0x7ff7b40e19bc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf8`, holds `7f 19 0e b4 f7 7f 00 00`. As a number that is `0x7ff7b40e197f`.

#### Step 116 of 648, line 741: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19bc <Draw_Top.Draw_Top_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e19bd     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000404bfc0    0x00007ff7b40e1800
0x5ffe20:    0x000000000407d710    0x0000000000000001
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdf8` becomes `0x5ffdf0`. Then the number `0x7ff7b41c3130` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffdf0`. `rip` was `0x7ff7b40e19bc` and is now `0x7ff7b40e19bd`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf0`, holds `30 31 1c b4 f7 7f 00 00`. As a number that is `0x7ff7b41c3130`.

#### Step 117 of 648, line 742: `sub rsp, 48`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19bd <Draw_Top.Draw_Top_Push_Registers+1>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e19c1     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff7b4182115     140701855129877        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
```

- **What:** `rsp` held 6290928 (in hex `0x5ffdf0`). The processor calculates 6290928 − 48 = 6290880 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdf0` and is now `0x5ffdc0`. `rip` was `0x7ff7b40e19bd` and is now `0x7ff7b40e19c1`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 118 of 648, line 743: `mov ecx, [Score]`

*load the points*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19c1 <Draw_Top.Draw_Top_Push_Registers+5>:    mov    ecx,DWORD PTR [rip+0xe17ed]        # 0x7ff7b41c31b4 <Score>
(gdb) x/4xb 0x7ff7b41c31b4
0x7ff7b41c31b4 <Score>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e19c7     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
(gdb) x/4xb 0x7ff7b41c31b4
0x7ff7b41c31b4 <Score>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7b41c31b4`. It copies 4 bytes from the memory at `[Score]` into `ecx`. The number is `0`. Before, `ecx` held `0xb4182115`. That old number is gone now. The memory at `[Score]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff7b4182115` and is now `0x0`. `rip` was `0x7ff7b40e19c1` and is now `0x7ff7b40e19c7`. The instruction is 6 bytes long (`8b 0d ed 17 0e 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41c31b4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 119 of 648, line 744: `lea rdx, [Digits]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19c7 <Draw_Top.Draw_Top_Push_Registers+11>:    lea    rdx,[rip+0xe173e]        # 0x7ff7b41c310c <Digits>
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e19ce     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7b41c310c     140701855396108        r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b41c310c` goes into `rdx`.
- **Registers:**  `rdx` was `0x0` and is now `0x7ff7b41c310c`. `rip` was `0x7ff7b40e19c7` and is now `0x7ff7b40e19ce`. The instruction is 7 bytes long (`48 8d 15 3e 17 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 648, line 745: `call Write_Score`

*make a text*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19ce <Draw_Top.Draw_Top_Push_Registers+18>:    call   0x7ff7b40e1909 <Write_Score.Write_Score_Start>
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1909     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff7b41c310c     140701855396108        r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b40e19d3`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Write_Score`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdc0` and is now `0x5ffdb8`. `rip` was `0x7ff7b40e19ce` and is now `0x7ff7b40e1909`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdb8`, holds `d3 19 0e b4 f7 7f 00 00`. As a number that is `0x7ff7b40e19d3`.

#### Step 121 of 648, line 669: `mov eax, ecx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1909 <Write_Score.Write_Score_Start>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e190b     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x7ff7b41c310c     140701855396108        r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `0`. Before, `eax` held 219 (in hex `0xdb`). That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xdb` and is now `0x0`. `rip` was `0x7ff7b40e1909` and is now `0x7ff7b40e190b`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 648, line 670: `mov r10, rdx`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff7b40e190b <Write_Score.Write_Score_Start+2>:    mov    r10,rdx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e190e     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                    * r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x7ff7b41c310c     140701855396108        r11 0x7ff7b4182115     140701855129877        ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** It copies 8 bytes from `rdx` into `r10`. The number is `0x7ff7b41c310c`. Before, `r10` held `0`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x0` and is now `0x7ff7b41c310c`. `rip` was `0x7ff7b40e190b` and is now `0x7ff7b40e190e`. The instruction is 3 bytes long (`49 89 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 648, line 671: `mov r11d, 10`

*load the divisor*

```text
(gdb) x/i $rip
=> 0x7ff7b40e190e <Write_Score.Write_Score_Start+5>:    mov    r11d,0xa
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1914     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x7ff7b41c310c     140701855396108      * r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** It puts the number 10 (in hex `0xa`) into `r11d`. That fills 4 bytes. Before, `r11d` held `0xb4182115`. That old number is gone now. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x7ff7b4182115` and is now `0xa`. `rip` was `0x7ff7b40e190e` and is now `0x7ff7b40e1914`. The instruction is 6 bytes long (`41 bb 0a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 648, line 672: `mov ecx, 5`

*begin with the last place*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1914 <Write_Score.Write_Score_Start+11>:    mov    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1919     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5                5                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x7ff7b41c310c     140701855396108        r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** It puts the number `5` into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x5`. `rip` was `0x7ff7b40e1914` and is now `0x7ff7b40e1919`. The instruction is 5 bytes long (`b9 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 648, line 674: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1919 <Write_Score.Write_Score_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e191b     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x5                5                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
* rdx 0x0                0                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0xb41c310c`.
- **Registers:**  `rdx` was `0x7ff7b41c310c` and is now `0x0`. `rip` was `0x7ff7b40e1919` and is now `0x7ff7b40e191b`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 648, line 675: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x7ff7b40e191b <Write_Score.Write_Score_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e191e     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5                5                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x0                0                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 0. It is divided by `r11d`, which is 10. Division gives two results: 0 : 10 = 0, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rip` was `0x7ff7b40e191b` and is now `0x7ff7b40e191e`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 648, line 676: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x7ff7b40e191e <Write_Score.Write_Score_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1921     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
* rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** `edx` held `0`. The processor calculates 0 + 48 = 48 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x30`. `rip` was `0x7ff7b40e191e` and is now `0x7ff7b40e1921`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 648, line 677: `mov [r10+rcx], dl`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1921 <Write_Score.Write_Score_Next+8>:    mov    BYTE PTR [r10+rcx*1],dl
(gdb) x/1xb 0x7ff7b41c3111
0x7ff7b41c3111 <Digits+5>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1925     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
(gdb) x/1xb 0x7ff7b41c3111
0x7ff7b41c3111 <Digits+5>:    0x30
```

- **What:** First the processor works out the address. `r10` holds `0x7ff7b41c310c` and `rcx` holds `5`. It calculates `r10+rcx` and gets `0x7ff7b41c3111`. It copies 1 byte from `dl` into the memory at `[r10+rcx]`. The number is 48 (in hex `0x30`). Before, the memory at `[r10+rcx]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7b40e1921` and is now `0x7ff7b40e1925`. The instruction is 4 bytes long (`41 88 14 0a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7b41c3111` were `00` and are now `30`. The lowest byte stands first.

**This page shows the steps 1 to 128 of the 648 steps of `clock`.** You find all of them in the extra book [49-game2d.pdf](../textbook/steps/49-game2d.pdf).

The other steps follow in [Week 70a](../WEEK070/WEEK070a.md).

---

## More Programs

The extra book [49-game2d.pdf](../textbook/steps/49-game2d.pdf) shows the steps of the other programs of this chapter, too: `broken` (933), `fixed` (1014), `gold` (648), `hunt` (669), `key` (664), `record` (688).

[Back to Week 69](WEEK069.md)
