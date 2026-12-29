;
; FILE: broken.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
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
extern IsKeyDown                                                ; asks if a key is held down
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
GRAY                          equ 0xFF5A5446                    ; dark gray
GOLD                          equ 0xFF32BEFA                    ; warm yellow
WHITE                         equ 0xFFEEF0EB                    ; nearly white
DARK                          equ 0xFF2D2A23                    ; nearly invisible
LEFT                          equ 263                           ; number of the key
RIGHT                         equ 262                           ; number of the key
UP                            equ 265                           ; number of the key
DOWN                          equ 264                           ; number of the key
TILE                          equ 32                            ; pixels of one tile
COLUMNS                       equ 20                            ; tiles in one row
ROWS                          equ 11                            ; rows of the map
TOP                           equ 48                            ; pixels above the map
SIZE                          equ 22                            ; pixels of player and guards
MARGIN                        equ 5                             ; free pixels around them in a tile

struc Look                                                      ; how a letter of the map looks
.letter:
  resd      1                                                   ; the letter
.gap:
  resd      1                                                   ; free pixels at each side
.color:
  resd      1                                                   ; color
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Data Run", 0                                       ; title of the window
Map:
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
Player:
  dd        37.0, 37.0                                          ; place of the player on the map
Speed:
  dd        120.0                                               ; the player, pixels per second
Time_Most:
  dd        0.05                                                ; longest time of one picture

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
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
  cmp       r12d, 1                                             ; compare with the count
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
; @brief   Moves the player through the map.
;
; @details First everything moves, then everything is drawn.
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
  call      Read_Time                                           ; how much time has passed?
  call      Move_Player                                         ; move the player
  call      Draw_Map                                            ; draw all tiles
  lea       rcx, [Player]                                       ; load address of the place
  mov       edx, GREEN                                          ; load the color
  call      Draw_Thing                                          ; draw the player
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
