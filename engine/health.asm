;
; FILE: health.asm
;
; DESCRIPTION:
; Items, numbers on the screen, and the rules of the game.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Armor                                                    ; armor of the player
extern Bullets                                                  ; bullets that the player has
extern Clear_Doors                                              ; forgets all doors and lifts
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Paper                                               ; draws a flat picture
extern Draw_Things                                              ; draws all things
extern Draw_Walls                                               ; draws all walls of the map
extern Draw_Weapon                                              ; draws the weapon in the hand
extern DrawRectangle                                            ; draws a filled box
extern Drop_Body                                                ; puts a body on the floor at once
extern Eye                                                      ; where the player looks from
extern Fall_Body                                                ; lets a body stand or fall
extern Free_Map                                                 ; gives the room of the map back
extern Get_Sprite                                               ; gets a picture of a thing
extern Has_Shotgun                                              ; says if the player has a shotgun
extern Health                                                   ; health of the player
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Length                                                   ; measures the length of an arrow
extern Level_Done                                               ; says if the level is finished
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Load_Things                                              ; puts all things in their places
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Pictures                                                 ; table with all pictures
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Red_Clock                                                ; seconds that the window stays red
extern Reset_Health                                             ; makes the player healthy
extern Reset_Weapon                                             ; gives the player a new start
extern Set_Eye                                                  ; puts the eye above the player
extern Shells                                                   ; shells that the player has
extern Sounds_Wanted                                            ; sounds that somebody asked for
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Step_Enemies                                             ; runs all enemies for one picture
extern Step_Things                                              ; runs all items and effects
extern Step_Weapon                                              ; reads the keys of the weapon
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Things                                                   ; all things of the running game
extern Turn_Player                                              ; turns the player
extern Use_Hand                                                 ; uses what is in front of us
extern Walk_Player                                              ; finds the way of the player
extern Weapon_Now                                               ; weapon in the hand

global Load_Screen                                              ; loads numbers and letters
global Draw_Number                                              ; draws a number, digit by digit
global Draw_Letters                                             ; draws text in the middle
global Take_Items                                               ; lets the player take items
global Count_Enemies                                            ; counts the living enemies
global Draw_Status                                              ; draws all numbers
global Draw_Ending                                              ; shows how the level ended
global Step_Level                                               ; runs the whole level
global Draw_Level_Now                                           ; draws the whole level
global Start_Level                                              ; loads a map and begins it

DIGIT_WIDTH                   equ 14                            ; points for one digit
STATUS_TOP                    equ 176                           ; upper edge of the numbers
STATUS_FEET                   equ 193                           ; lower edge of the pictures

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_Digits:
  dq        "STTNUM0"                                           ; picture of the number 0
Name_Percent:
  dq        "STTPRCNT"                                          ; picture of the percent sign
Name_Letter:
  dq        "STCFN033"                                          ; picture of the letter 33
Name_Heart:
  dq        "MEDIA0"                                            ; picture for health
Name_Vest:
  dq        "ARM1A0"                                            ; picture for armor
Name_Bullets:
  dq        "CLIPA0"                                            ; picture for bullets
Name_Shells:
  dq        "SHELA0"                                            ; picture for shells
Any_Height:
  dd        100000.0                                            ; the eye may be anywhere at first
Take_Extra:
  dd        8.0                                                 ; items may be a little farther
Fall_Eye:
  dd        60.0                                                ; so fast the eye of the dead sinks
Low_Eye:
  dd        8.0                                                 ; so high is the eye of the dead
Red_Glass:
  dd        0x40001EDC                                          ; red that lets a lot through
Dark_Glass:
  dd        0xA0000000                                          ; black that lets a little through
Text_Dead:
  db        "YOU ARE DEAD", 0                                   ; text after the last hit
Text_Again:
  db        "PRESS ENTER TO TRY AGAIN", 0                       ; what to do then
Text_Done:
  db        "LEVEL COMPLETE", 0                                 ; text at the exit
Text_Enemies:
  db        "ENEMIES LEFT", 0                                   ; text in front of the number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Digits:
  resd      10                                                  ; pictures of the ten digits
Percent:
  resd      1                                                   ; picture of the percent sign
Heart:
  resd      1                                                   ; picture for health
Vest:
  resd      1                                                   ; picture for armor
Ammo_Looks:
  resd      2                                                   ; pictures for bullets and shells
Alphabet:
  resd      64                                                  ; pictures of all letters

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads numbers and letters.
;
; @details Only the last letters of the names change.
;
; @param   None
; @retval  None
;
Load_Screen:
.Load_Screen_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, [Name_Digits]                                  ; begin with the number 0
  xor       r12d, r12d                                          ; it is place 0
.Load_Screen_Digit:
  mov       rcx, rbx                                            ; load the name
  call      Get_Sprite                                          ; get the picture
  lea       r10, [Digits]                                       ; load address of the table
  mov       [r10+r12*4], eax                                    ; store the number
  mov       rax, 0x1000000000000                                ; one in the seventh letter
  add       rbx, rax                                            ; go to the next digit
  inc       r12d                                                ; count it
  cmp       r12d, 10                                            ; compare with ten
  jb        .Load_Screen_Digit                                  ; repeat for all
  mov       rcx, [Name_Percent]                                 ; load the name
  call      Get_Sprite                                          ; get the picture
  mov       [Percent], eax                                      ; store the number
  mov       rcx, [Name_Heart]                                   ; load the name
  call      Get_Sprite                                          ; get the picture
  mov       [Heart], eax                                        ; store the number
  mov       rcx, [Name_Vest]                                    ; load the name
  call      Get_Sprite                                          ; get the picture
  mov       [Vest], eax                                         ; store the number
  mov       rcx, [Name_Bullets]                                 ; load the name
  call      Get_Sprite                                          ; get the picture
  mov       [Ammo_Looks], eax                                   ; store the number
  mov       rcx, [Name_Shells]                                  ; load the name
  call      Get_Sprite                                          ; get the picture
  mov       [Ammo_Looks+4], eax                                 ; store the number
  xor       r12d, r12d                                          ; begin with code 33
.Load_Screen_Letter:
  mov       ecx, r12d                                           ; load the place
  call      Letter_Name                                         ; what is its name?
  mov       rcx, rax                                            ; load the name
  call      Get_Sprite                                          ; get the picture
  lea       r10, [Alphabet]                                     ; load address of the table
  mov       [r10+r12*4], eax                                    ; store the number
  inc       r12d                                                ; go to the next letter
  cmp       r12d, 58                                            ; codes 33 to 90 are there
  jb        .Load_Screen_Letter                                 ; repeat for all
.Load_Screen_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Makes the name of the picture of a letter.
;
; @details STCFN065 is the letter with the code 65.
;
; @param   ecx  code minus 33
; @retval  rax  name, packed
;
Letter_Name:
.Letter_Name_Start:
  mov       eax, ecx                                            ; copy the number
  add       eax, 33                                             ; it is the code now
  xor       edx, edx                                            ; div needs edx
  mov       r10d, 10                                            ; load ten
  div       r10d                                                ; the last digit is the rest
  add       edx, '0'                                            ; make it a letter
  shl       edx, 8                                              ; it is the last letter of the name
  add       eax, '0'                                            ; the digit before, as a letter
  or        eax, edx                                            ; both together
  shl       rax, 48                                             ; they are letters 7 and 8
  mov       r10, 0x0000FFFFFFFFFFFF                             ; the first six letters
  and       r10, [Name_Letter]                                  ; from the name of the first one
  or        rax, r10                                            ; the whole name
  ret                                                           ; return to caller

;
; @brief   Gives the width of a picture.
;
; @details A picture that isn't there is 4 points wide, like a space.
;
; @param   ecx  number of the picture
; @retval  eax  width
;
Picture_Width:
.Picture_Width_Start:
  mov       eax, 4                                              ; expect a space
  test      ecx, ecx                                            ; is there a picture?
  jz        .Picture_Width_Done                                 ; branch if not
  shl       ecx, 5                                              ; 32 bytes for each picture
  lea       r10, [Pictures]                                     ; load address of the table
  mov       eax, [r10+rcx+Picture.width]                        ; load the width
.Picture_Width_Done:
  ret                                                           ; return to caller

;
; @brief   Draws a number, digit by digit.
;
; @details It begins with the last digit and goes to the left.
;
; @param   ecx  number
; @param   edx  X of the right edge
; @param   r8d  Y
; @retval  None
;
Draw_Number:
.Draw_Number_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       r12d, edx                                           ; keep X
  mov       r13d, r8d                                           ; keep Y
.Draw_Number_Next:
  mov       eax, ebx                                            ; copy the number
  xor       edx, edx                                            ; div needs edx
  mov       r10d, 10                                            ; load ten
  div       r10d                                                ; the rest is the last digit
  mov       ebx, eax                                            ; keep what is before it
  sub       r12d, DIGIT_WIDTH                                   ; one digit to the left
  lea       r10, [Digits]                                       ; load address of the table
  mov       eax, [r10+rdx*4]                                    ; load the picture
  mov       r8d, r13d                                           ; load Y
  mov       edx, r12d                                           ; load X
  mov       ecx, eax                                            ; load the picture
  call      Draw_Paper                                          ; draw it
  test      ebx, ebx                                            ; is anything left?
  jnz       .Draw_Number_Next                                   ; repeat if there is
.Draw_Number_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws text in the middle.
;
; @details It is measured first, then drawn. Only large letters are there.
;
; @param   rcx  address of the text
; @param   edx  Y
; @retval  None
;
Draw_Letters:
.Draw_Letters_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the text
  mov       r13d, edx                                           ; keep Y
  mov       r14, rcx                                            ; begin with the first letter
  xor       r12d, r12d                                          ; the text is 0 wide so far
.Draw_Letters_Measure:
  movzx     ecx, byte [r14]                                     ; load a letter
  test      ecx, ecx                                            ; is it the end?
  jz        .Draw_Letters_Middle                                ; branch if it is
  call      Letter_Picture                                      ; which picture is it?
  mov       ecx, eax                                            ; load the number
  call      Picture_Width                                       ; how wide is it?
  add       r12d, eax                                           ; the text grows
  inc       r14                                                 ; go to the next letter
  jmp       .Draw_Letters_Measure                               ; repeat
.Draw_Letters_Middle:
  neg       r12d                                                ; what is left of 320 points
  add       r12d, 320                                           ; is free on both sides
  sar       r12d, 1                                             ; so half of it is on the left
.Draw_Letters_Next:
  movzx     ecx, byte [rbx]                                     ; load a letter
  test      ecx, ecx                                            ; is it the end?
  jz        .Draw_Letters_Pop_Registers                         ; branch if it is
  call      Letter_Picture                                      ; which picture is it?
  mov       r14d, eax                                           ; keep the number
  mov       ecx, eax                                            ; load it
  mov       edx, r12d                                           ; load X
  mov       r8d, r13d                                           ; load Y
  call      Draw_Paper                                          ; draw it
  mov       ecx, r14d                                           ; load the number
  call      Picture_Width                                       ; how wide is it?
  add       r12d, eax                                           ; go to the right
  inc       rbx                                                 ; go to the next letter
  jmp       .Draw_Letters_Next                                  ; repeat
.Draw_Letters_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds the picture of a letter.
;
; @details A code without a picture gives 0, and that is a space.
;
; @param   ecx  code of the letter
; @retval  eax  number of the picture, or 0
;
Letter_Picture:
.Letter_Picture_Start:
  xor       eax, eax                                            ; expect a space
  sub       ecx, 33                                             ; the first picture has the code 33
  cmp       ecx, 58                                             ; compare with their number
  jae       .Letter_Picture_Done                                ; branch if there is none
  lea       r10, [Alphabet]                                     ; load address of the table
  mov       eax, [r10+rcx*4]                                    ; load the picture
.Letter_Picture_Done:
  ret                                                           ; return to caller

;
; @brief   Gives the player what an item holds.
;
; @details Nobody can take health that they don't need.
;
; @param   rcx  address of the kind
; @retval  eax  1 if the player took it, else 0
;
Give_Gift:
.Give_Gift_Start:
  mov       eax, 1                                              ; expect that it is taken
  mov       r10d, [rcx+Kind.amount]                             ; load how much it is
  mov       r11d, [rcx+Kind.gift]                               ; load what it is
  cmp       r11d, GIVES_HEALTH                                  ; is it health?
  je        .Give_Gift_Health                                   ; branch if it is
  cmp       r11d, GIVES_ARMOR                                   ; is it armor?
  je        .Give_Gift_Armor                                    ; branch if it is
  cmp       r11d, GIVES_BULLETS                                 ; are these bullets?
  je        .Give_Gift_Bullets                                  ; branch if they are
  cmp       r11d, GIVES_SHOTGUN                                 ; is it a shotgun?
  jne       .Give_Gift_Shells                                   ; branch if not
  mov       dword [Has_Shotgun], 1                              ; the player has one now
  mov       dword [Weapon_Now], 1                               ; and holds it
.Give_Gift_Shells:
  add       [Shells], r10d                                      ; more shells
  ret                                                           ; return to caller
.Give_Gift_Bullets:
  add       [Bullets], r10d                                     ; more bullets
  ret                                                           ; return to caller
.Give_Gift_Armor:
  cmp       [Armor], r10d                                       ; is there as much already?
  jge       .Give_Gift_No                                       ; branch if there is
  mov       [Armor], r10d                                       ; new armor
  ret                                                           ; return to caller
.Give_Gift_Health:
  cmp       dword [Health], 100                                 ; is the player healthy?
  jge       .Give_Gift_No                                       ; branch if so
  add       r10d, [Health]                                      ; more health
  mov       r11d, 100                                           ; load the most
  cmp       r10d, r11d                                          ; compare both
  cmovg     r10d, r11d                                          ; never more than that
  mov       [Health], r10d                                      ; store it
  ret                                                           ; return to caller
.Give_Gift_No:
  xor       eax, eax                                            ; it stays where it is
  ret                                                           ; return to caller

;
; @brief   Lets the player take items.
;
; @details Whoever stands on an item takes it.
;
; @param   None
; @retval  None
;
Take_Items:
.Take_Items_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Things]                                       ; begin with the first entry
  mov       r12d, MOST_THINGS                                   ; load the number of entries
.Take_Items_Next:
  test      dword [rbx+Thing.flags], ITEM                       ; is it an item?
  jz        .Take_Items_Skip                                    ; branch if not
  movss     xmm0, [rbx+Body.x]                                  ; load X
  subss     xmm0, [Player+Body.x]                               ; way to the player, X
  movss     xmm1, [rbx+Body.y]                                  ; load Y
  subss     xmm1, [Player+Body.y]                               ; way to the player, Y
  call      Length                                              ; how far is it?
  movss     xmm1, [rbx+Body.radius]                             ; load its radius
  addss     xmm1, [Player+Body.radius]                          ; and that of the player
  addss     xmm1, [Take_Extra]                                  ; and a little more
  comiss    xmm0, xmm1                                          ; is it near enough?
  ja        .Take_Items_Skip                                    ; branch if not
  mov       rcx, [rbx+Thing.kind]                               ; load the kind
  call      Give_Gift                                           ; does the player want it?
  test      eax, eax                                            ; is the answer no?
  jz        .Take_Items_Skip                                    ; branch if it is
  mov       dword [rbx+Thing.flags], 0                          ; nobody takes it twice
  mov       qword [rbx+Thing.kind], 0                           ; the entry is free again
  or        dword [Sounds_Wanted], 1 << SOUND_ITEM              ; ask for a sound
.Take_Items_Skip:
  add       rbx, Thing_size                                     ; go to the next one
  dec       r12d                                                ; one less to do
  jnz       .Take_Items_Next                                    ; repeat for all
.Take_Items_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Counts the living enemies.
;
; @details Their flags say so.
;
; @param   None
; @retval  eax  number of enemies
;
Count_Enemies:
.Count_Enemies_Start:
  xor       eax, eax                                            ; none so far
  lea       r10, [Things]                                       ; begin with the first entry
  mov       r11d, MOST_THINGS                                   ; load the number of entries
.Count_Enemies_Next:
  mov       edx, [r10+Thing.flags]                              ; load the flags
  and       edx, ENEMY                                          ; 4 for a living enemy, else 0
  shr       edx, 2                                              ; 1 for a living enemy
  add       eax, edx                                            ; count it
  add       r10, Thing_size                                     ; go to the next one
  dec       r11d                                                ; one less to do
  jnz       .Count_Enemies_Next                                 ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Covers the window with colored glass.
;
; @details The first byte of a color says how much one sees through it.
;
; @param   ecx  color
; @retval  None
;
Cover_Window:
.Cover_Window_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       [rsp+32], ecx                                       ; the color is place 5
  xor       ecx, ecx                                            ; left edge
  xor       edx, edx                                            ; top edge
  mov       r8d, WIDTH                                          ; the whole width
  mov       r9d, HEIGHT                                         ; the whole height
  call      DrawRectangle                                       ; draw it
.Cover_Window_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws all numbers.
;
; @details After a hit, the window turns red for a moment.
;
; @param   None
; @retval  None
;
Draw_Status:
.Draw_Status_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xorps     xmm0, xmm0                                          ; load 0
  comiss    xmm0, [Red_Clock]                                   ; is there time left?
  jae       .Draw_Status_Health                                 ; branch if not
  mov       ecx, [Red_Glass]                                    ; load the color
  call      Cover_Window                                        ; cover the window
.Draw_Status_Health:
  mov       ecx, [Heart]                                        ; load the picture
  mov       edx, 22                                             ; load X of its middle
  mov       r8d, STATUS_FEET                                    ; load Y of its feet
  call      Draw_Paper                                          ; draw it
  mov       ecx, [Health]                                       ; load the number
  mov       edx, 82                                             ; load X of its right edge
  mov       r8d, STATUS_TOP                                     ; load Y
  call      Draw_Number                                         ; draw it
  mov       ecx, [Percent]                                      ; load the picture
  mov       edx, 82                                             ; load X
  mov       r8d, STATUS_TOP                                     ; load Y
  call      Draw_Paper                                          ; draw it
  mov       ecx, [Armor]                                        ; load the number
  test      ecx, ecx                                            ; is there armor?
  jz        .Draw_Status_Ammo                                   ; branch if not
  mov       edx, 82                                             ; load X of its right edge
  mov       r8d, STATUS_TOP-22                                  ; load Y
  call      Draw_Number                                         ; draw it
  mov       ecx, [Vest]                                         ; load the picture
  mov       edx, 22                                             ; load X of its middle
  mov       r8d, STATUS_FEET-22                                 ; load Y of its feet
  call      Draw_Paper                                          ; draw it
.Draw_Status_Ammo:
  mov       eax, [Weapon_Now]                                   ; load the weapon
  lea       r10, [Ammo_Looks]                                   ; load address of the table
  mov       ecx, [r10+rax*4]                                    ; load the picture
  mov       edx, 300                                            ; load X of its middle
  mov       r8d, STATUS_FEET                                    ; load Y of its feet
  call      Draw_Paper                                          ; draw it
  mov       ecx, [Bullets]                                      ; load the number of bullets
  cmp       dword [Weapon_Now], 0                               ; is it the pistol?
  cmovne    ecx, [Shells]                                       ; if not, load the shells
  mov       edx, 286                                            ; load X of its right edge
  mov       r8d, STATUS_TOP                                     ; load Y
  call      Draw_Number                                         ; draw it
.Draw_Status_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shows how the level ended.
;
; @details Nothing is drawn while the game goes on.
;
; @param   None
; @retval  None
;
Draw_Ending:
.Draw_Ending_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cmp       dword [Level_Done], 0                               ; did the player find the exit?
  jne       .Draw_Ending_Done                                   ; branch if so
  cmp       dword [Health], 0                                   ; is the player dead?
  jne       .Draw_Ending_Pop_Registers                          ; branch if not
  mov       ecx, [Dark_Glass]                                   ; load the color
  call      Cover_Window                                        ; cover the window
  lea       rcx, [Text_Dead]                                    ; load the text
  mov       edx, 80                                             ; load Y
  call      Draw_Letters                                        ; write it
  jmp       .Draw_Ending_Again                                  ; and what to do
.Draw_Ending_Done:
  mov       ecx, [Dark_Glass]                                   ; load the color
  call      Cover_Window                                        ; cover the window
  lea       rcx, [Text_Done]                                    ; load the text
  mov       edx, 60                                             ; load Y
  call      Draw_Letters                                        ; write it
  lea       rcx, [Text_Enemies]                                 ; load the text
  mov       edx, 80                                             ; load Y
  call      Draw_Letters                                        ; write it
  call      Count_Enemies                                       ; how many are left?
  mov       ecx, eax                                            ; load the number
  mov       edx, 176                                            ; load X of its right edge
  mov       r8d, 92                                             ; load Y
  call      Draw_Number                                         ; draw it
.Draw_Ending_Again:
  lea       rcx, [Text_Again]                                   ; load the text
  mov       edx, 120                                            ; load Y
  call      Draw_Letters                                        ; write it
.Draw_Ending_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Lets the eye of a dead player sink.
;
; @details The world goes on, only the player doesn't.
;
; @param   None
; @retval  None
;
Step_Dead:
.Step_Dead_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm0, [Fall_Eye]                                    ; units in one second
  mulss     xmm0, [Step]                                        ; units in this picture
  movss     xmm1, [Eye+8]                                       ; load the height of the eye
  subss     xmm1, xmm0                                          ; a little lower
  movss     xmm0, [Player+Body.z]                               ; load the feet
  addss     xmm0, [Low_Eye]                                     ; so low at the end
  maxss     xmm1, xmm0                                          ; no lower than that
  movss     [Eye+8], xmm1                                       ; store it
.Step_Dead_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Runs a living player for one picture.
;
; @details Turn, walk, fall, use, shoot and take, in this order.
;
; @param   None
; @retval  None
;
Step_Living:
.Step_Living_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player want to go?
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Move_X]                                      ; load the way, X
  movss     xmm1, [Move_Y]                                      ; load the way, Y
  call      Move_Body                                           ; go there
  lea       rcx, [Player]                                       ; load the player
  call      Fall_Body                                           ; stand on the floor
  mov       ecx, 'E'                                            ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .Step_Living_Weapon                                 ; branch if it is
  call      Use_Hand                                            ; use what is in front
.Step_Living_Weapon:
  call      Step_Weapon                                         ; choose and shoot
  call      Take_Items                                          ; take what lies here
  call      Set_Eye                                             ; the eye follows
.Step_Living_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Runs the whole level.
;
; @details It stops when the player finds the exit.
;
; @param   None
; @retval  None
;
Step_Level:
.Step_Level_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cmp       dword [Level_Done], 0                               ; is the level finished?
  jne       .Step_Level_Pop_Registers                           ; branch if it is
  movss     xmm0, [Red_Clock]                                   ; load the time of the red window
  subss     xmm0, [Step]                                        ; a little less now
  movss     [Red_Clock], xmm0                                   ; store it
  call      Move_Doors                                          ; doors and lifts
  cmp       dword [Health], 0                                   ; is the player dead?
  je        .Step_Level_Dead                                    ; branch if so
  call      Step_Living                                         ; run the player
  jmp       .Step_Level_Things                                  ; go on
.Step_Level_Dead:
  call      Step_Dead                                           ; the eye sinks
.Step_Level_Things:
  call      Step_Things                                         ; items and effects
  call      Step_Enemies                                        ; and the enemies
.Step_Level_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws the whole level.
;
; @details First the world, then what lies flat on the screen.
;
; @param   None
; @retval  None
;
Draw_Level_Now:
.Draw_Level_Now_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; the walls
  call      Draw_Floors                                         ; floors and ceilings
  call      Draw_Things                                         ; and everything in the rooms
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
  cmp       dword [Health], 0                                   ; is the player dead?
  je        .Draw_Level_Now_Status                              ; branch if so, no weapon then
  call      Draw_Weapon                                         ; the weapon
.Draw_Level_Now_Status:
  call      Draw_Status                                         ; the numbers
  call      Draw_Ending                                         ; and how it ended
.Draw_Level_Now_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Loads a map and begins it.
;
; @details It also begins the same map again.
;
; @param   rcx  name of the map
; @retval  eax  1 if it worked, else 0
;
Start_Level:
.Start_Level_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  call      Clear_Doors                                         ; no door moves
  call      Free_Map                                            ; forget the map before
  mov       rcx, rbx                                            ; load the name
  call      Load_Map                                            ; load the map
  test      eax, eax                                            ; did it work?
  jz        .Start_Level_Pop_Registers                          ; branch if not
  call      Make_Floors                                         ; cut the floors
  test      eax, eax                                            ; did it work?
  jz        .Start_Level_Pop_Registers                          ; branch if not
  call      Load_Pictures                                       ; load the pictures
  call      Load_Things                                         ; put things in place
  call      Reset_Health                                        ; full health
  call      Reset_Weapon                                        ; one pistol
  call      Place_Player                                        ; go to the start
  test      eax, eax                                            ; is there one?
  jz        .Start_Level_Pop_Registers                          ; branch if not
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
  mov       eax, [Any_Height]                                   ; load a great height
  mov       [Eye+8], eax                                        ; the eye may go anywhere at first
  call      Set_Eye                                             ; the eye is above the feet
  mov       eax, 1                                              ; it worked
.Start_Level_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
