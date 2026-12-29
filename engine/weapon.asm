;
; FILE: weapon.asm
;
; DESCRIPTION:
; Holds the weapons, aims, shoots and hurts.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Thing                                                ; puts a new thing on the map
extern Aim_Ray                                                  ; points the ray at a place
extern Cosine                                                   ; calculates the cosine of an angle
extern Cross                                                    ; finds the side of an arrow
extern Dot                                                      ; measures how two arrows agree
extern Eye_Tilt                                                 ; how far the player looks up
extern Follow_Ray                                               ; finds the first line that counts
extern Get_Sprite                                               ; gets a picture of a thing
extern GetRandomValue                                           ; gives a number by chance
extern IsKeyDown                                                ; asks if a key is held down
extern IsMouseButtonDown                                        ; asks if a mouse button is down
extern Pictures                                                 ; table with all pictures
extern Player                                                   ; the player as a body
extern Ray                                                      ; a straight way: start and arrow
extern Ray_End                                                  ; which part of the way is free
extern rlBegin                                                  ; begins to take corners
extern rlColor4ub                                               ; takes the color of a corner
extern rlEnd                                                    ; ends the shape
extern rlSetTexture                                             ; chooses the picture
extern rlTexCoord2f                                             ; takes the place in the picture
extern rlVertex3f                                               ; takes the place of a corner
extern Sine                                                     ; calculates the sine of an angle
extern Sounds_Wanted                                            ; sounds that somebody asked for
extern Step                                                     ; seconds since the last picture
extern Stops_Ray                                                ; asks if a line stops the ray
extern Things                                                   ; all things of the running game

global Bullets                                                  ; bullets that the player has
global Shells                                                   ; shells that the player has
global Weapon_Now                                               ; weapon in the hand
global Has_Shotgun                                              ; says if the player has a shotgun
global Noise                                                    ; says if a shot was heard
global Draw_Paper                                               ; draws a flat picture
global Load_Weapons                                             ; loads the pictures of all weapons
global Hurt_Thing                                               ; takes health from an enemy
global Can_See                                                  ; asks if a thing sees the player
global Shoot                                                    ; shoots with the weapon
global Step_Weapon                                              ; reads the keys of the weapon
global Draw_Weapon                                              ; draws the weapon in the hand
global Reset_Weapon                                             ; gives the player a new start

PAPER                         equ WIDTH/320                     ; pixels for one point of 1993
WEAPON_TOP                    equ 32                            ; how far down the weapon hangs
KEY_CTRL                      equ 341                           ; number of the key

struc Weapon                                                    ; one weapon, 40 bytes
.name:
  resq      1                                                   ; name of its first picture
.flash:
  resq      1                                                   ; name of its flash
.damage:
  resd      1                                                   ; damage of one bullet
.bullets:
  resd      1                                                   ; bullets of one shot
.spread:
  resd      1                                                   ; degrees that they go astray
.time:
  resd      1                                                   ; seconds for one shot
.letters:
  resq      1                                                   ; pictures of one shot
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     8                                                   ; begin at a multiple of 8
Weapons:
  dq        "PISGA0", "PISFA0"                                  ; pistol and its flash
  dd        9, 1, 2.0, 0.4                                      ; damage, bullets, spread, seconds
  dq        "ABCB"                                              ; pictures of one shot
  dq        "SHTGA0", "SHTFA0"                                  ; shotgun and its flash
  dd        8, 7, 7.0, 0.95                                     ; damage, bullets, spread, seconds
  dq        "AABCDDCB"                                          ; pictures of one shot
Shot_Range:
  dd        2000.0                                              ; units that a bullet flies
Gun_Height:
  dd        36.0                                                ; from the feet to the weapon
Chest:
  dd        36.0                                                ; height at which a bullet hits
Thousand:
  dd        0.001                                               ; one divided by 1000
Flash_Time:
  dd        0.08                                                ; seconds that the flash is seen
Last:
  dd        1.0                                                 ; last row or column of a picture
Before_Wall:
  dd        0.99                                                ; dust is a little before the wall
Letters:
  dd        4                                                   ; number of pictures of the pistol
  dd        8                                                   ; number of pictures of the shotgun
Bullets:
  dd        50                                                  ; number of bullets
Shells:
  dd        0                                                   ; number of shells

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Weapon_Now:
  resd      1                                                   ; 0 is the pistol, 1 the shotgun
Has_Shotgun:
  resd      1                                                   ; 1 if so
Noise:
  resd      1                                                   ; 1 if so
Shot_Clock:
  resd      1                                                   ; seconds until the weapon is ready
Weapon_Looks:
  resd      8                                                   ; four pictures for each weapon
Flash_Looks:
  resd      2                                                   ; one flash for each weapon
Aim_X:
  resd      1                                                   ; arrow of the bullet, X
Aim_Y:
  resd      1                                                   ; arrow of the bullet, Y
Next_Far:
  resd      1                                                   ; units to this enemy
Aim_Far:
  resd      1                                                   ; units to the nearest enemy so far
Spot:
  resd      3                                                   ; a place: X, Y and height
Spot_2:
  resd      3                                                   ; another place
Frame_Left:
  resd      1                                                   ; edges of a picture on the screen
Frame_Top:
  resd      1                                                   ; upper edge
Frame_Right:
  resd      1                                                   ; right edge
Frame_Bottom:
  resd      1                                                   ; lower edge

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sends one corner of a flat picture.
;
; @details Its height is always 0.
;
; @param   xmm0  place across
; @param   xmm1  place down
; @param   xmm2  X on the screen
; @param   xmm3  Y on the screen
; @retval  None
;
Put_Point:
.Put_Point_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  movss     [Spot], xmm2                                        ; keep X
  movss     [Spot+4], xmm3                                      ; keep Y
  call      rlTexCoord2f                                        ; say the place in the picture
  movss     xmm0, [Spot]                                        ; load X
  movss     xmm1, [Spot+4]                                      ; load Y
  xorps     xmm2, xmm2                                          ; no depth
  call      rlVertex3f                                          ; say the place on the screen
.Put_Point_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws a flat picture.
;
; @details Places are as in 1993: 320 across and 200 down.
;
; @param   ecx  number of the picture
; @param   edx  X
; @param   r8d  Y
; @retval  None
;
Draw_Paper:
.Draw_Paper_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  test      ecx, ecx                                            ; is there a picture?
  jz        .Draw_Paper_Pop_Registers                           ; branch if not
  mov       ebx, ecx                                            ; copy the number
  shl       rbx, 5                                              ; 32 bytes for each picture
  lea       r10, [Pictures]                                     ; load address of the table
  add       rbx, r10                                            ; address of this picture
  sub       edx, [rbx+Picture.left]                             ; the picture knows its place, X
  sub       r8d, [rbx+Picture.top]                              ; the picture knows its place, Y
  mov       eax, edx                                            ; copy X
  add       eax, [rbx+Picture.width]                            ; the right edge
  imul      eax, eax, PAPER                                     ; in pixels
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [Frame_Right], xmm0                                 ; keep it
  mov       eax, r8d                                            ; copy Y
  add       eax, [rbx+Picture.height]                           ; the lower edge
  imul      eax, eax, PAPER                                     ; in pixels
  cvtsi2ss  xmm0, eax                                           ; make it a float
  movss     [Frame_Bottom], xmm0                                ; keep it
  imul      edx, edx, PAPER                                     ; the left edge in pixels
  cvtsi2ss  xmm0, edx                                           ; make it a float
  movss     [Frame_Left], xmm0                                  ; keep it
  imul      r8d, r8d, PAPER                                     ; the upper edge in pixels
  cvtsi2ss  xmm0, r8d                                           ; make it a float
  movss     [Frame_Top], xmm0                                   ; keep it
  mov       ecx, [rbx+Picture.card]                             ; load the number of the card
  call      rlSetTexture                                        ; use this picture
  mov       ecx, 7                                              ; pieces with four corners
  call      rlBegin                                             ; begin
  mov       ecx, 255                                            ; red
  mov       edx, 255                                            ; green
  mov       r8d, 255                                            ; blue
  mov       r9d, 255                                            ; not clear
  call      rlColor4ub                                          ; the picture keeps its colors
.Draw_Paper_Corners:
  xorps     xmm0, xmm0                                          ; first column
  xorps     xmm1, xmm1                                          ; first row
  movss     xmm2, [Frame_Left]                                  ; at the left edge
  movss     xmm3, [Frame_Top]                                   ; at the upper edge
  call      Put_Point                                           ; send it
  xorps     xmm0, xmm0                                          ; first column
  movss     xmm1, [Last]                                        ; last row
  movss     xmm2, [Frame_Left]                                  ; at the left edge
  movss     xmm3, [Frame_Bottom]                                ; at the lower edge
  call      Put_Point                                           ; send it
  movss     xmm0, [Last]                                        ; last column
  movss     xmm1, [Last]                                        ; last row
  movss     xmm2, [Frame_Right]                                 ; at the right edge
  movss     xmm3, [Frame_Bottom]                                ; at the lower edge
  call      Put_Point                                           ; send it
  movss     xmm0, [Last]                                        ; last column
  xorps     xmm1, xmm1                                          ; first row
  movss     xmm2, [Frame_Right]                                 ; at the right edge
  movss     xmm3, [Frame_Top]                                   ; at the upper edge
  call      Put_Point                                           ; send it
  call      rlEnd                                               ; the picture is complete
.Draw_Paper_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Loads the pictures of all weapons.
;
; @details Only the fifth letter of the name changes.
;
; @param   None
; @retval  None
;
Load_Weapons:
.Load_Weapons_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Weapons]                                      ; begin with the pistol
  xor       r12d, r12d                                          ; it is number 0
.Load_Weapons_Next:
  mov       rcx, [rbx+Weapon.flash]                             ; load the name of the flash
  call      Get_Sprite                                          ; get the picture
  lea       r10, [Flash_Looks]                                  ; load address of the table
  mov       [r10+r12*4], eax                                    ; store the number
  mov       r14, [rbx+Weapon.name]                              ; load the name of the weapon
  xor       r13d, r13d                                          ; begin with picture A
.Load_Weapons_Picture:
  mov       rcx, r14                                            ; load the name
  call      Get_Sprite                                          ; get the picture
  lea       r10d, [r13+r12*4]                                   ; four places for each weapon
  lea       r11, [Weapon_Looks]                                 ; load address of the table
  mov       [r11+r10*4], eax                                    ; store the number
  mov       rax, 0x100000000                                    ; one in the fifth letter
  add       r14, rax                                            ; A becomes B
  inc       r13d                                                ; count the picture
  cmp       r13d, 4                                             ; compare with four
  jb        .Load_Weapons_Picture                               ; repeat for all
  add       rbx, Weapon_size                                    ; go to the next weapon
  inc       r12d                                                ; count it
  cmp       r12d, 2                                             ; compare with their number
  jb        .Load_Weapons_Next                                  ; repeat for all
.Load_Weapons_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Takes health from an enemy.
;
; @details It feels the hit, or it falls.
;
; @param   rcx  address of the thing
; @param   edx  damage
; @retval  None
;
Hurt_Thing:
.Hurt_Thing_Start:
  test      dword [rcx+Thing.flags], ENEMY                      ; is it a living enemy?
  jz        .Hurt_Thing_Done                                    ; branch if not
  mov       dword [rcx+Thing.clock], 0                          ; a new state begins
  mov       dword [rcx+Thing.state], HURTS                      ; it feels the hit
  or        dword [Sounds_Wanted], 1 << SOUND_HIT               ; ask for a sound
  sub       [rcx+Thing.health], edx                             ; take the health
  jg        .Hurt_Thing_Done                                    ; branch if something is left
  mov       dword [rcx+Thing.state], FALLS                      ; it falls
  or        dword [Sounds_Wanted], 1 << SOUND_FALL              ; ask for a sound
  mov       dword [rcx+Thing.flags], 0                          ; nobody hits it or bumps into it
.Hurt_Thing_Done:
  ret                                                           ; return to caller

;
; @brief   Gives a small angle by chance.
;
; @details The numbers from raylib are whole, so it asks for thousands.
;
; @param   xmm0  largest angle
; @retval  xmm0  angle, also below zero
;
Random_Spread:
.Random_Spread_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  movss     [Spot_2], xmm0                                      ; keep the largest one
  mov       ecx, -1000                                          ; smallest number
  mov       edx, 1000                                           ; largest number
  call      GetRandomValue                                      ; ask for one
  cvtsi2ss  xmm0, eax                                           ; make it a float
  mulss     xmm0, [Thousand]                                    ; from -1 to 1
  mulss     xmm0, [Spot_2]                                      ; times the largest angle
.Random_Spread_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Finds the first enemy in the way of a bullet.
;
; @details A dot product says how far, a cross product how far beside.
;
; @param   None
; @retval  rax  address of the enemy, or 0
;
Find_Target:
.Find_Target_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       eax, [Shot_Range]                                   ; load the range
  mov       [Aim_Far], eax                                      ; nobody is nearer so far
  xor       r13d, r13d                                          ; no enemy so far
  lea       rbx, [Things]                                       ; begin with the first entry
  mov       r12d, MOST_THINGS                                   ; load the number of entries
.Find_Target_Next:
  test      dword [rbx+Thing.flags], ENEMY                      ; is it a living enemy?
  jz        .Find_Target_Skip                                   ; branch if not
  movss     xmm0, [Aim_X]                                       ; load the arrow, X
  movss     xmm1, [Aim_Y]                                       ; load the arrow, Y
  movss     xmm2, [rbx+Body.x]                                  ; load X
  subss     xmm2, [Player+Body.x]                               ; way to the enemy, X
  movss     xmm3, [rbx+Body.y]                                  ; load Y
  subss     xmm3, [Player+Body.y]                               ; way to the enemy, Y
  call      Cross                                               ; how far beside the bullet?
  mulss     xmm0, xmm0                                          ; the square has no sign
  movss     xmm1, [rbx+Body.radius]                             ; load the radius
  mulss     xmm1, xmm1                                          ; its square
  comiss    xmm0, xmm1                                          ; does the bullet hit?
  ja        .Find_Target_Skip                                   ; branch if not
  movss     xmm0, [Aim_X]                                       ; load the arrow, X
  movss     xmm1, [Aim_Y]                                       ; load the arrow, Y
  call      Dot                                                 ; how far along the bullet?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is it in front?
  jbe       .Find_Target_Skip                                   ; branch if it is behind
  comiss    xmm0, [Aim_Far]                                     ; is it the nearest one?
  jae       .Find_Target_Skip                                   ; branch if not
  movss     [Next_Far], xmm0                                    ; keep how far it is
  mov       rcx, rbx                                            ; load the enemy
  call      Can_See                                             ; is a wall between us?
  test      eax, eax                                            ; is the answer yes?
  jz        .Find_Target_Skip                                   ; branch if there is one
  mov       eax, [Next_Far]                                     ; load how far it is
  mov       [Aim_Far], eax                                      ; it is the nearest one now
  mov       r13, rbx                                            ; keep the enemy
.Find_Target_Skip:
  add       rbx, Thing_size                                     ; go to the next one
  dec       r12d                                                ; one less to do
  jnz       .Find_Target_Next                                   ; repeat for all
  mov       rax, r13                                            ; load the result
.Find_Target_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks if a thing sees the player.
;
; @details A ray goes from the weapon to the chest.
;
; @param   rcx  address of the thing
; @retval  eax  1 if they do, else 0
;
Can_See:
.Can_See_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rax, [Player+Body.x]                                ; load X and Y at once
  mov       [Spot], rax                                         ; the ray begins there
  movss     xmm0, [Player+Body.z]                               ; load the feet of the player
  addss     xmm0, [Gun_Height]                                  ; up to the weapon
  movss     [Spot+8], xmm0                                      ; the ray begins there
  mov       rax, [rcx+Body.x]                                   ; load X and Y at once
  mov       [Spot_2], rax                                       ; the ray ends there
  movss     xmm0, [rcx+Body.z]                                  ; load the feet of the thing
  addss     xmm0, [Chest]                                       ; up to the chest
  movss     [Spot_2+8], xmm0                                    ; the ray ends there
  lea       rcx, [Spot]                                         ; load the start
  lea       rdx, [Spot_2]                                       ; load the end
  call      Aim_Ray                                             ; make the ray
  lea       rcx, [Stops_Ray]                                    ; walls and steps count
  call      Follow_Ray                                          ; is anything in the way?
  test      rax, rax                                            ; look at the answer
  sete      al                                                  ; 1 if nothing is
  movzx     eax, al                                             ; make it a dword
.Can_See_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shows dust where a bullet hits a wall.
;
; @details The bullet flies as the player looks, also up and down.
;
; @param   None
; @retval  None
;
Hit_Wall:
.Hit_Wall_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rax, [Player+Body.x]                                ; load X and Y at once
  mov       [Ray], rax                                          ; the ray begins there
  movss     xmm0, [Player+Body.z]                               ; load the feet of the player
  addss     xmm0, [Gun_Height]                                  ; up to the weapon
  movss     [Ray+8], xmm0                                       ; the ray begins there
  movss     xmm0, [Aim_X]                                       ; load the arrow, X
  mulss     xmm0, [Shot_Range]                                  ; as long as the bullet flies
  movss     [Ray+12], xmm0                                      ; way of the ray, X
  movss     xmm0, [Aim_Y]                                       ; load the arrow, Y
  mulss     xmm0, [Shot_Range]                                  ; as long as the bullet flies
  movss     [Ray+16], xmm0                                      ; way of the ray, Y
  movss     xmm0, [Eye_Tilt]                                    ; load the tilt
  call      Sine                                                ; how much does it climb?
  mulss     xmm0, [Shot_Range]                                  ; as long as the bullet flies
  movss     [Ray+20], xmm0                                      ; way of the ray, height
  lea       rcx, [Stops_Ray]                                    ; walls and steps count
  call      Follow_Ray                                          ; what does it hit?
  test      rax, rax                                            ; is there anything?
  jz        .Hit_Wall_Pop_Registers                             ; branch if not
  movss     xmm3, [Ray_End]                                     ; load the part of the way
  mulss     xmm3, [Before_Wall]                                 ; a little less
  movss     xmm0, [Ray+12]                                      ; load the way, X
  mulss     xmm0, xmm3                                          ; this part
  addss     xmm0, [Ray]                                         ; from the start
  movss     [Spot], xmm0                                        ; X of the dust
  movss     xmm0, [Ray+16]                                      ; load the way, Y
  mulss     xmm0, xmm3                                          ; this part
  addss     xmm0, [Ray+4]                                       ; from the start
  movss     [Spot+4], xmm0                                      ; Y of the dust
  mulss     xmm3, [Ray+20]                                      ; this part of the height
  addss     xmm3, [Ray+8]                                       ; from the start
  movss     [Spot+8], xmm3                                      ; height of the dust
  mov       ecx, DUST                                           ; load the number of the dust
  lea       rdx, [Spot]                                         ; load the place
  call      Add_Thing                                           ; put it there
  test      rax, rax                                            ; did it work?
  jz        .Hit_Wall_Pop_Registers                             ; branch if not
  mov       r10d, [Spot+8]                                      ; load the height
  mov       [rax+Body.z], r10d                                  ; it floats there
.Hit_Wall_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shoots one bullet.
;
; @details It hurts the first enemy in its way, or it hits a wall.
;
; @param   ecx  damage
; @param   xmm0  angle
; @retval  None
;
Shoot_Bullet:
.Shoot_Bullet_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12d, ecx                                           ; keep the damage
  movss     [Spot_2+4], xmm0                                    ; keep the angle
  call      Cosine                                              ; its cosine
  movss     [Aim_X], xmm0                                       ; arrow of the bullet, X
  movss     xmm0, [Spot_2+4]                                    ; load the angle
  call      Sine                                                ; its sine
  movss     [Aim_Y], xmm0                                       ; arrow of the bullet, Y
  call      Find_Target                                         ; who is in its way?
  mov       rbx, rax                                            ; keep the enemy
  test      rax, rax                                            ; is there one?
  jz        .Shoot_Bullet_Wall                                  ; branch if not
  mov       rcx, rbx                                            ; load the enemy
  mov       edx, r12d                                           ; load the damage
  call      Hurt_Thing                                          ; hurt it
  mov       ecx, BLOOD                                          ; load the number of the blood
  mov       rdx, rbx                                            ; X and Y are at the start
  call      Add_Thing                                           ; put it there
  test      rax, rax                                            ; did it work?
  jz        .Shoot_Bullet_Pop_Registers                         ; branch if not
  movss     xmm0, [rbx+Body.z]                                  ; load the feet of the enemy
  addss     xmm0, [Chest]                                       ; up to the chest
  movss     [rax+Body.z], xmm0                                  ; it floats there
  jmp       .Shoot_Bullet_Pop_Registers                         ; done
.Shoot_Bullet_Wall:
  call      Hit_Wall                                            ; show some dust
.Shoot_Bullet_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Takes one bullet or shell.
;
; @details Each weapon has its own.
;
; @param   None
; @retval  eax  1 if there was one, else 0
;
Take_Shot:
.Take_Shot_Start:
  lea       r10, [Bullets]                                      ; load address of the bullets
  lea       r11, [Shells]                                       ; load address of the shells
  cmp       dword [Weapon_Now], 0                               ; is it the pistol?
  cmovne    r10, r11                                            ; if not, take shells
  xor       eax, eax                                            ; expect that there is none
  cmp       dword [r10], 0                                      ; is there one?
  je        .Take_Shot_Done                                     ; branch if not
  dec       dword [r10]                                         ; one less
  mov       eax, 1                                              ; there was one
.Take_Shot_Done:
  ret                                                           ; return to caller

;
; @brief   Shoots with the weapon.
;
; @details A shotgun shoots seven small bullets at once.
;
; @param   None
; @retval  None
;
Shoot:
.Shoot_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  xorps     xmm0, xmm0                                          ; load 0
  comiss    xmm0, [Shot_Clock]                                  ; is the weapon ready?
  jb        .Shoot_Pop_Registers                                ; branch if not
  call      Take_Shot                                           ; is there something to shoot?
  test      eax, eax                                            ; look at the answer
  jz        .Shoot_Pop_Registers                                ; branch if not
  mov       dword [Noise], 1                                    ; everybody hears it
  mov       eax, [Weapon_Now]                                   ; 0 is the pistol, 1 the shotgun
  bts       [Sounds_Wanted], eax                                ; ask for its sound
  imul      ebx, [Weapon_Now], Weapon_size                      ; bytes before this weapon
  lea       r10, [Weapons]                                      ; load address of the table
  add       rbx, r10                                            ; address of this weapon
  mov       eax, [rbx+Weapon.time]                              ; load the time of one shot
  mov       [Shot_Clock], eax                                   ; so long it is busy
  mov       r12d, [rbx+Weapon.bullets]                          ; load the number of bullets
.Shoot_Next:
  movss     xmm0, [rbx+Weapon.spread]                           ; load the spread
  call      Random_Spread                                       ; a small angle by chance
  addss     xmm0, [Player+Body.angle]                           ; from where the player looks
  mov       ecx, [rbx+Weapon.damage]                            ; load the damage
  call      Shoot_Bullet                                        ; shoot it
  dec       r12d                                                ; one less to do
  jnz       .Shoot_Next                                         ; repeat for all
.Shoot_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Reads the keys of the weapon.
;
; @details 1 and 2 choose, Ctrl or the mouse shoots.
;
; @param   None
; @retval  None
;
Step_Weapon:
.Step_Weapon_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm0, [Shot_Clock]                                  ; load the time that is left
  subss     xmm0, [Step]                                        ; a little less now
  xorps     xmm1, xmm1                                          ; load 0
  maxss     xmm0, xmm1                                          ; never below 0
  movss     [Shot_Clock], xmm0                                  ; store it
  comiss    xmm0, xmm1                                          ; is the weapon busy?
  ja        .Step_Weapon_Pop_Registers                          ; branch if it is
  mov       ecx, '1'                                            ; load the key
  call      IsKeyDown                                           ; is it down?
  test      al, al                                              ; is the answer no?
  jz        .Step_Weapon_Second                                 ; branch if it is
  mov       dword [Weapon_Now], 0                               ; take the pistol
.Step_Weapon_Second:
  mov       ecx, '2'                                            ; load the key
  call      IsKeyDown                                           ; is it down?
  test      al, al                                              ; is the answer no?
  jz        .Step_Weapon_Shoot                                  ; branch if it is
  cmp       dword [Has_Shotgun], 0                              ; is there a shotgun?
  je        .Step_Weapon_Shoot                                  ; branch if not
  mov       dword [Weapon_Now], 1                               ; take it
.Step_Weapon_Shoot:
  mov       ecx, KEY_CTRL                                       ; load the key
  call      IsKeyDown                                           ; is it down?
  test      al, al                                              ; is the answer yes?
  jnz       .Step_Weapon_Fire                                   ; branch if it is
  xor       ecx, ecx                                            ; the left button is number 0
  call      IsMouseButtonDown                                   ; is it down?
  test      al, al                                              ; is the answer no?
  jz        .Step_Weapon_Pop_Registers                          ; branch if it is
.Step_Weapon_Fire:
  call      Shoot                                               ; shoot
.Step_Weapon_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws the weapon in the hand.
;
; @details Its picture depends on the time since the shot.
;
; @param   None
; @retval  None
;
Draw_Weapon:
.Draw_Weapon_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12d, [Weapon_Now]                                  ; load the number
  imul      ebx, r12d, Weapon_size                              ; bytes before this weapon
  lea       r10, [Weapons]                                      ; load address of the table
  add       rbx, r10                                            ; address of this weapon
  movss     xmm0, [rbx+Weapon.time]                             ; load the time of one shot
  subss     xmm0, [Shot_Clock]                                  ; how long ago was it?
  comiss    xmm0, [Flash_Time]                                  ; is the flash still seen?
  ja        .Draw_Weapon_Picture                                ; branch if not
  lea       r10, [Flash_Looks]                                  ; load address of the table
  mov       ecx, [r10+r12*4]                                    ; load the flash
  xor       edx, edx                                            ; it knows its place
  mov       r8d, WEAPON_TOP                                     ; how far down it hangs
  call      Draw_Paper                                          ; draw it
.Draw_Weapon_Picture:
  mov       r11d, 'A'                                           ; expect a weapon that rests
  movss     xmm0, [Shot_Clock]                                  ; load the time that is left
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is it busy?
  jbe       .Draw_Weapon_Draw                                   ; branch if not
  movss     xmm0, [rbx+Weapon.time]                             ; load the time of one shot
  subss     xmm0, [Shot_Clock]                                  ; how long ago was it?
  divss     xmm0, [rbx+Weapon.time]                             ; as a part of the shot
  lea       r10, [Letters]                                      ; load address of the numbers
  cvtsi2ss  xmm1, dword [r10+r12*4]                             ; load the number of pictures
  mulss     xmm0, xmm1                                          ; which picture is it?
  cvttss2si eax, xmm0                                           ; cut off what is behind the point
  movzx     r11d, byte [rbx+Weapon.letters+rax]                 ; load its letter
.Draw_Weapon_Draw:
  sub       r11d, 'A'                                           ; A is picture 0
  lea       r10d, [r11+r12*4]                                   ; four places for each weapon
  lea       r11, [Weapon_Looks]                                 ; load address of the table
  mov       ecx, [r11+r10*4]                                    ; load the picture
  xor       edx, edx                                            ; it knows its place
  mov       r8d, WEAPON_TOP                                     ; how far down it hangs
  call      Draw_Paper                                          ; draw it
.Draw_Weapon_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Gives the player a new start.
;
; @details One pistol and fifty bullets, as in 1993.
;
; @param   None
; @retval  None
;
Reset_Weapon:
.Reset_Weapon_Store:
  mov       dword [Weapon_Now], 0                               ; the pistol
  mov       dword [Has_Shotgun], 0                              ; no shotgun
  mov       dword [Bullets], 50                                 ; fifty bullets
  mov       dword [Shells], 0                                   ; no shells
  mov       dword [Shot_Clock], 0                               ; the weapon is ready
  mov       dword [Noise], 0                                    ; nobody heard anything
  ret                                                           ; return to caller
