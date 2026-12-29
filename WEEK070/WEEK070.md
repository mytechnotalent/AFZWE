# Week 70: Project: A 2D Game, Chips, Guards and the End

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Build a complete game out of small functions
- Make a map from letters
- Stop the player at walls, and let them slide along
- Let guards walk, and end the game in the right way

This week belongs to **Chapter 49: Project: a 2D game** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 69

Last week was about *Project: A 2D Game, the Map and the Walls*. You should be able to explain these sentences in your own words:

- A letter in the map is a tile in the world
- Test each direction alone, and the player slides along walls
- Ask the map before you move
- Every step ends with a game that runs

---

## Part 1: Step 3: chips and the exit

`Take_Things` looks at the tile below the center of the player. If there is an `o`, the letter in the map becomes a point. **The chip is gone, because the map has changed.** The next frame draws the map without it:

**`WEEK070/game.asm`**

```nasm
.Take_Things_Chip:
  mov       byte [rax], '.'                                     ; the tile is empty now
  add       dword [Score], 10                                   ; ten points
  dec       dword [Chips]                                       ; one chip less
  jnz       .Take_Things_Pop_Registers                          ; there are more
  mov       rax, [Exit]                                         ; load address of the exit
  mov       byte [rax], 'O'                                     ; open it
.Take_Things_Pop_Registers:
```

When the last chip is taken, the program writes an `O` into the map where the `E` was. This letter has another look in the table, white. And if the player stands on an `O`, the game is won. `E` itself does nothing. So no special question “is the exit open?” is needed anywhere.

The points are shown with six digits. The function `Write_Score` for this was your work in chapter 35.

---

## Part 2: Step 4: the guards

A guard has a place, an axis and a way: 1.0 is forward, −1.0 is back.

**`WEEK070/game.asm`**

```nasm
struc Guard                                                     ; one guard
.place:
  resd      2                                                   ; column and row
.axis:
  resd      1                                                   ; 0 to the side, 1 up and down
.way:
  resd      1                                                   ; 1.0 forward, -1.0 back
endstruc
```

It moves with the **same function** as the player, `Try_Move`. If there was no room, it turns around. In a float the sign is only the highest bit, as you know from chapter 43. So one `xor` is enough:

**`WEEK070/game.asm`**

```nasm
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
```

Has it caught you? By the rule of Pythagoras you would need a square root. But if you only want to know whether the distance is below 20, compare the **squares**: is it below 400? The answer is the same, and the root is saved:

**`WEEK070/game.asm`**

```nasm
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
```

---

## Part 3: Step 5: beginning and end

The game is always in one of four states: title, running, won or lost. You know state machines from the door in chapter 48.

![Figure](img/WEEK070-FIG01.svg)

*Four states. From WON and LOST the space bar leads back to PLAY.*

**`WEEK070/game.asm`**

```nasm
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
.Play_Pop_Registers:
```

`Start_Game` copies the level letter by letter into a second room, `Map`. Only the copy is changed during the game, so the original is ready for the next try. While copying, `Put_Letter` takes out the player and the guards and makes structs of them, because letters can’t move by half a tile.

And here is the whole loop, the heart of the game:

**`WEEK070/game.asm`**

```nasm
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
```

Two calls. **First one step of the world, then one picture of it.** The 3D engine in the next part has the same loop.

---

## Part 4: The code of this lesson

Here is the complete game. Don’t be afraid of its length. You have seen each function already.

**`WEEK070/game.asm`**

```nasm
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

Now build it, start it and play it:

```powershell
PS> nasm -f win64 game.asm
PS> gcc game.obj -o game.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> .\game.exe
```

> **Try it**
>
> 1. Draw your own level. Each row must have exactly 20 letters, and there must be 11 rows. Is every chip reachable?
> 2. Make the guards faster than the player. Is the game still possible?
> 3. Give floors a look, too. Which line do you add, and where?

---

## Part 5: Common mistakes

- **A row has 19 letters.** Everything behind it moves by one place, and the walls look like stairs.
- **There is a gap in the outer wall.** The player leaves the map, and the program reads letters from memory that is no map.
- **Both axes in one step.** The player sticks to walls.
- **`Try_Move` keeps the wrong place.** Then the guard stays in the wall for ever.

See every line of the programs of this chapter at work in [WEEK070a.md](WEEK070a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. In which order?

These things happen in one frame. Write the numbers 1 to 6 in front of them.

\_\_\_\_\_\_\_\_ draw the map

\_\_\_\_\_\_\_\_ read the time

\_\_\_\_\_\_\_\_ show the picture

\_\_\_\_\_\_\_\_ move the player

\_\_\_\_\_\_\_\_ draw the player

\_\_\_\_\_\_\_\_ has a guard caught the player?

### 2. Which tile?

The upper left corner of the player is at (100, 70), and the box is 22 pixels wide and high. In which column and row does each of the four corners lie? A tile has 32 pixels. What are the numbers of these tiles in the map with 20 columns?

### 3. Be the repair shop

In `broken.asm` the player walks half into the walls on the right and below, but never into those on the left and above. In `Is_Free` one number is wrong. Which one?

![broken](broken.png)

*The green box stands partly in the wall.*

### 4. More points

Write `gold.asm`: add a second kind of chip with the letter `$`. It gives 50 points. (The `O` is taken already.) Write down which places in the program you must change before you begin. How many are there?

### 5. A hunter

Write `hunt.asm`: add a guard `c` that follows the player. Use your `chase.asm`. What does it do at walls? Is it too strong? Find a speed that is fair.

### 6. The clock is running

In `clock.asm` the player has 60 seconds. Show the time that is left as a bar below the points. When it is over, the game is lost. You need a new number in `Start_Game`, one step in `Play`, and one box in `Draw_Top`.

### 7. The best score

Write `record.asm`: keep the best score in a file, like in chapter 40. Read it when the program begins. Write it only when a game ends with more points. Where in the program is the best place for that?

### 8. For the game

A door and a key! In `key.asm` the tile `D` is a locked door and `k` is the key. The door stops the player **and** the guards. When the player takes the key, the door disappears. First write down: what is new in the table of looks, in `Is_Free` and in `Take_Things`? FighterVex has keys and doors, too, and there it works in the same way: a line in the map says which key it needs.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. Why is the map copied before a game begins?
2. How do you get from pixels to the number of a tile?
3. Why does the player move first to the side and then up and down?
4. Why is the time of a frame limited?
5. How do you compare distances without a square root?
6. What are the four states of the game?
7. *Chapter 43:* Which bit is the sign of a float?
8. *Chapter 36:* How large is one `Guard`?
9. *Chapter 48:* What would happen without delta time?

---

## Part 8: The end of part 4

Look back for a moment. In chapter 2 you had a lamp and a switch. Now you have built a game, without an engine, without a kit, instruction by instruction. You know what every instruction in it does. Not many people can say that.

In the next part the map stands up. The walls get a height, the floor gets a picture, and you look through the eyes of the player.

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK070`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK070
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [clock.asm](clock.asm) | Solution: Data Run with a time limit. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [game.asm](game.asm) | Data Run: get all the chips and leave. Letters make the map. The player collects the chips, avoids the guards and leaves through the exit. |
| [gold.asm](gold.asm) | The game with a second kind of chip that gives 50 points. Letters make the map. The player collects the chips, avoids the guards and leaves through the exit. *(solution of an exercise)* |
| [hunt.asm](hunt.asm) | The game with a guard that follows the player. Letters make the map. The player collects the chips, avoids the guards and leaves through the exit. *(solution of an exercise)* |
| [key.asm](key.asm) | Solution: Data Run with a locked door and its key. *(solution of an exercise)* |
| [map.asm](map.asm) | Draws the map of the game from letters. |
| [record.asm](record.asm) | The game keeps the best score in a file. Letters make the map. The player collects the chips, avoids the guards and leaves through the exit. *(solution of an exercise)* |
| [walk.asm](walk.asm) | The player walks and can't go through walls. |

A program with a window needs the library raylib, too:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK070a.md](WEEK070a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [49-game2d.pdf](../textbook/steps/49-game2d.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Taking a chip changes the map.
2. Guards turn around at walls.
3. A game has states: begin, play, won, lost.
4. Small functions are easy to repair.

---

## Glossary

|               |                                                      |
| ------------- | ---------------------------------------------------- |
| **tile**      | A square of the map. All of them have the same size. |
| **collision** | Two things want the same place in the world.         |
| **level**     | The data of one part of the game.                    |
| **state**     | What a game or a thing is doing right now.           |

---

## Additional Resources

- [Slides of this week](WEEK070-SLIDES.pdf)
- [Every step in GDB](WEEK070a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/49-game2d.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 69](../WEEK069/WEEK069.md) | [All weeks](../README.md#syllabus) | [Week 71](../WEEK071/WEEK071.md)
