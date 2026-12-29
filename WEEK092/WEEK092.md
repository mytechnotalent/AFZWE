# Week 92: A Weapon: Aiming with Two Products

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

- Find out who is in the way of a bullet
- Describe weapons as rows of a table
- Make a weapon wait until it is ready
- Draw flat pictures over the world

This week belongs to **Chapter 64: A weapon** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 91

Last week was about *Things: Eight Sides, Solid Bodies and New Things*. You should be able to explain these sentences in your own words:

- Two angles choose one of eight pictures
- Mirrored pictures save half of the work
- Solid things stop a body
- New things can appear while the world runs

---

A bullet is so quick that you never see it fly. So we don’t move it through the world at all. We ask one single question: **who is in its way?** Games call this hitscan. And you know everything already that you need for the answer.

---

## Part 1: Who gets hit?

You look along an arrow with the length 1. Every enemy is somewhere on the map. Take the way from you to the enemy as a second arrow, and calculate both products from chapter 52:

![Figure](img/WEEK092-FIG01.svg)

*The bullet hits, because the blue way is shorter than the radius.*

- The **cross product** says how far the enemy is **beside** the bullet. If that is less than its radius, the bullet hits.
- The **dot product** says how far **along** the bullet it is. Less than 0 means behind you. And of all enemies that are hit, the one with the smallest number is the first.

This works so simply only because the arrow has the length 1. Then the products are real units.

**`engine/weapon.asm`**

```nasm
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
```

One question is still open: is there a wall between you? `Can_See` sends a ray as in chapter 62, from your weapon to the chest of the enemy. In the next chapter, enemies will use the same function to look for **you**.

> **Stop and predict**
>
> You look to the east. An enemy with the radius 20 stands 300 units to the east and 15 units to the north. A second one stands 200 units to the east and 25 units to the north. Whom do you hit?

The first one. 15 is less than 20. The second one is nearer, but your bullet flies past it with a gap of 5 units. By the way: height doesn’t count here. In classic Doom you don’t need to aim up or down, and neither do you with our engine.

---

## Part 2: Two weapons, one table

**`engine/weapon.asm`**

```nasm
Weapons:
  dq        "PISGA0", "PISFA0"                                  ; pistol and its flash
  dd        9, 1, 2.0, 0.4                                      ; damage, bullets, spread, seconds
  dq        "ABCB"                                              ; pictures of one shot
  dq        "SHTGA0", "SHTFA0"                                  ; shotgun and its flash
  dd        8, 7, 7.0, 0.95                                     ; damage, bullets, spread, seconds
  dq        "AABCDDCB"                                          ; pictures of one shot
Shot_Range:
```

|                           | **Pistol** | **Shotgun** |
| ------------------------- | ---------- | ----------- |
| damage of one bullet      | 9          | 8           |
| bullets at once           | 1          | 7           |
| spread in degrees         | 2          | 7           |
| seconds between two shots | 0.4        | 0.95        |
| pictures of one shot      | `ABCB`     | `AABCDDCB`  |

A shotgun is only a pistol with other numbers! `Shoot` shoots as many bullets as the table says. Each gets a small random angle, the spread. Near an enemy all seven hit, together 56 points. Far away most of them fly past.

At the end `Shoot` asks for its sound with `bts`, *bit test and set*. It sets one single bit in memory. Its sister `bt` only looks at a bit and copies it into the carry flag.

`GetRandomValue` gives whole numbers only. So we ask for a number from −1000 to 1000 and divide it by 1000.

---

## Part 3: The clock of the weapon

You may hold the key, but the pistol only shoots every 0.4 seconds. `Shot_Clock` is a number that runs back to 0. As long as it is above 0, the weapon is busy. Such a clock is called a cooldown, and you will find one in nearly every game.

The same clock shows the movement. It says which part of the shot has gone by, and so which letter of the text `ABCB` is due. In the first 0.08 seconds a second picture lies on top: the flash.

---

## Part 4: Flat on the glass

The weapon doesn’t stand in the world. It is stuck to the window, as if painted on glass. So it is drawn last, **after** `Stop_View`, when corners are pixels again. `Draw_Paper` does it. All places are given as in 1993: 320 points across and 200 down, and each of them gets two pixels.

You will need `Draw_Paper` for all numbers and letters, too.

### `bt`: *bit test*

Copies one bit into the carry flag. The second operand is the **number** of the bit, not a mask.

**Flags it changes:** CF gets the bit. ZF stays as it was.

**`WEEK092/steps/bt.asm`**

```nasm
  xor       eax, eax                                            ; clear eax and the flags
  mov       eax, 0b00000100                                     ; only bit 2 is on
  mov       ecx, 2                                              ; number of the bit
  bt        eax, ecx                                            ; copy bit 2 into CF
  bt        eax, 0                                              ; copy bit 0 into CF
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**              | **What it does**                                             |
| -------- | --------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `xor eax, eax`        | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 31       | `mov eax, 0b00000100` | It puts the number `0b00000100` into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 32       | `mov ecx, 2`          | It puts the number 2 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 33       | `bt eax, ecx`         | It copies one bit of `eax` into CF: the bit whose number is in `ecx`. Nothing else changes. |
| 34       | `bt eax, 0`           | It copies one bit of `eax` into CF: the bit whose number is 0. Nothing else changes. |
| 35       | `ret`                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 92 bt
```

|          |                       |                     |           |          |
| -------- | --------------------- | ------------------- | --------- | -------- |
| **Step** | **Instruction**       | **`eax`**<br>binary | **`ecx`** | **`CF`** |
|          | at `main`             | `?`                 | `?`       | `?`      |
| 1        | `xor eax, eax`        | `00000000`          | `?`       | `0`      |
| 2        | `mov eax, 0b00000100` | `00000100`          | `?`       | `0`      |
| 3        | `mov ecx, 2`          | `00000100`          | `2`       | `0`      |
| 4        | `bt eax, ecx`         | `00000100`          | `2`       | `1`      |
| 5        | `bt eax, 0`           | `00000100`          | `2`       | `0`      |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6ed65145c <main+12>:  bt     eax,ecx
(gdb) info registers eax ecx eflags
eax            0x4                 4
ecx            0x2                 2
eflags         0x246               [ PF ZF IF ]
(gdb) stepi

(gdb) info registers eax ecx eflags
eax            0x4                 4
ecx            0x2                 2
eflags         0x247               [ CF PF ZF IF ]
```

**Look:** Bit 2 is on, so CF is 1. Bit 0 is off, so CF is 0. `eax` does not change. Afterwards `jc` or `jnc` can jump.

**In a game:** One bit for each thing of the map: is it still there?

### `bts`: *bit test and set*

Copies one bit into CF, and then turns it on.

**Flags it changes:** CF gets the bit. ZF stays as it was.

**`WEEK092/steps/bts.asm`**

```nasm
  xor       eax, eax                                            ; clear eax and the flags
  mov       eax, 0b00000100                                     ; only bit 2 is on
  bts       eax, 0                                              ; was it on? turn it on
  bts       eax, 0                                              ; ask again
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**              | **What it does**                                             |
| -------- | --------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `xor eax, eax`        | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 31       | `mov eax, 0b00000100` | It puts the number `0b00000100` into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 32       | `bts eax, 0`          | It copies one bit of `eax` into CF, the bit whose number is 0, and then sets this bit to 1. |
| 33       | `bts eax, 0`          | It copies one bit of `eax` into CF, the bit whose number is 0, and then sets this bit to 1. |
| 34       | `ret`                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 92 bts
```

|          |                       |                     |          |
| -------- | --------------------- | ------------------- | -------- |
| **Step** | **Instruction**       | **`eax`**<br>binary | **`CF`** |
|          | at `main`             | `?`                 | `?`      |
| 1        | `xor eax, eax`        | `00000000`          | `0`      |
| 2        | `mov eax, 0b00000100` | `00000100`          | `0`      |
| 3        | `bts eax, 0`          | `00000101`          | `0`      |
| 4        | `bts eax, 0`          | `00000101`          | `1`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff64ad71457 <main+7>:  bts    eax,0x0
(gdb) info registers eax eflags
eax            0x4                 4
eflags         0x246               [ PF ZF IF ]
(gdb) stepi

(gdb) info registers eax eflags
eax            0x5                 5
eflags         0x246               [ PF ZF IF ]
```

**Look:** In step 3 CF is 0: the bit was off. Now it is on. In step 4 CF is 1, and nothing changes any more. So you do something only the first time.

**In a game:** Each enemy is hit only once by the same shot.

---

## Part 5: What is left behind

A hit leaves something: `BLOOD` at the enemy, or `DUST` at the wall. Both are things from the table of the last chapter, and they disappear by themselves. Where exactly is the wall? `Follow_Ray` says at which part of the way. We take 99 percent of it, so that the dust is a little **in front of** the wall and not inside.

`Hurt_Thing` takes the health away. If nothing is left, the state becomes `FALLS`, and the flags become 0. From now on it isn’t solid any more, and no bullet finds it.

---

## Part 6: The code of this lesson

**`engine/weapon.asm`**

```nasm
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
```

**`WEEK092/shoot.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Things                                              ; draws all things
extern Draw_Walls                                               ; draws all walls of the map
extern Draw_Weapon                                              ; draws the weapon in the hand
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Load_Things                                              ; puts all things in their places
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Reset_Weapon                                             ; gives the player a new start
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step_Things                                              ; runs all items and effects
extern Step_Weapon                                              ; reads the keys of the weapon
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Turn_Player                                              ; turns the player
extern Use_Hand                                                 ; uses what is in front of us
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Weapon", 0                                         ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
My_Place:
  dd        700.0, 440.0                                        ; X and Y of the start
My_Angle:
  dd        0.0                                                 ; it looks there

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map and shoots.
;
; @details The enemies don't notice it yet.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  call      Load_Colors                                         ; load the colors
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  call      Load_Light                                          ; build the shader
  call      Load_Things                                         ; put things in place
  call      Load_Weapons                                        ; load the weapons
  call      Reset_Weapon                                        ; one pistol
  call      Place_Player                                        ; go to the start
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
  mov       rax, [My_Place]                                     ; load X and Y at once
  mov       [Player+Body.x], rax                                ; stand there
  mov       eax, [My_Angle]                                     ; load the angle
  mov       [Player+Body.angle], eax                            ; look there
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player go?
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Move_X]                                      ; load the way, X
  movss     xmm1, [Move_Y]                                      ; load the way, Y
  call      Move_Body                                           ; go there, if there is room
  lea       rcx, [Player]                                       ; load the player
  call      Fall_Body                                           ; stand on the floor, or fall
  mov       ecx, 'E'                                            ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Doors                                         ; branch if it is
  call      Use_Hand                                            ; use what is in front
.main_Doors:
  call      Move_Doors                                          ; doors and lifts go on
  call      Step_Weapon                                         ; choose and shoot
  call      Step_Things                                         ; items turn, lamps are solid
  call      Set_Eye                                             ; the eye follows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Draw_Things                                         ; draw all things
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
  call      Draw_Weapon                                         ; the weapon in the hand
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

![shoot](shoot.png)

*The left Ctrl key or the left mouse button shoots. The enemies don’t care yet.*

> **Try it**
>
> 1. Shoot at a wall from near and from far. Where is the dust?
> 2. Hold the key. Count the shots in ten seconds. Does it fit 0.4 seconds?
> 3. Give the pistol a spread of 0.0, then of 20.0.

---

## Part 7: Common mistakes

- **The arrow doesn’t have the length 1.** Then the cross product isn’t in units, and you hit too often or never.
- **Forgetting the dot product.** Then you hit enemies behind your back.
- **The weapon is drawn before `Stop_View`.** The places 160 and 200 are then places on the map, not on the window.
- **Every picture shoots.** Without the clock, 50 bullets are gone in one second.

See every line of the programs of this chapter at work in [WEEK092a.md](WEEK092a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Does it hit?

You stand at (0, 0) and look to the north: the arrow is (0, 1). Enemies with the radius 20 stand at these places. Calculate cross and dot. Whom does the bullet hit first?

| **Enemy**  | **Cross** | **Dot** | **Hit?** |
| ---------- | --------- | ------- | -------- |
| (10, 300)  |           |         |          |
| (30, 100)  |           |         |          |
| (−15, 200) |           |         |          |
| (0, −50)   |           |         |          |

### 2. Which weapon?

A demon has 150 points of health. How many pistol shots does it need, and how long does that take? How many shotgun shots, if all bullets hit? Which weapon is better near, and which one far away?

### 3. How wide?

The spread of the shotgun is 7 degrees to each side. How far beside the middle can a bullet be after 100 units? After 500? (sin 7° is about 0.12.)

### 4. Be the repair shop

In `broken.asm` you can shoot, but there is no weapon to be seen. `Draw_Weapon` is there. What is wrong with its place?

![broken](broken.png)

![fixed](fixed.png)

*Empty hands, and the solution.*

### 5. Begin with a shotgun

Write `shotgun.asm`. The player has the shotgun from the start and 50 shells. Which three numbers of the engine must you set, and when?

![shotgun](shotgun.png)

*Seven bullets at once.*

### 6. Crosshair

Write `cross.asm`. In the middle of the window is a small green cross made of two boxes. Calculate the places from `WIDTH` and `HEIGHT`, not with fixed numbers.

### 7. Kick

Write `kick.asm`. With every shot the view jumps up by 6 degrees. Afterwards, in each picture, 90 percent of the tilt remain. How do you notice that there was a shot? The engine leaves you a message in `Noise`.

### 8. For the game

Write `blast.asm`. The key B hurts all enemies in a circle of 400 units with 50 points. This is the core of every rocket and every exploding barrel. What must you change so that walls protect? And so that the damage gets smaller with the distance?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. What is hitscan?
2. What does the cross product say about a bullet and an enemy?
3. What does the dot product say about them?
4. What is the difference between pistol and shotgun in the code?
5. What is a cooldown?
6. Why is the weapon drawn after `Stop_View`?
7. *Chapter 62:* Why does `Follow_Ray` get the address of a function?
8. *Chapter 63:* Who takes the dust away?
9. *Chapter 21:* How would you set bit 3 of `eax` without `bts`?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK092`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK092
```

| Program | What it does |
| --- | --- |
| [blast.asm](blast.asm) | Solution: the key B hurts all enemies around you. *(solution of an exercise)* |
| [broken.asm](broken.asm) | A program with a mistake: the weapon is missing. |
| [cross.asm](cross.asm) | Solution: a small cross helps with aiming. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the weapon is drawn after Stop_View. *(solution of an exercise)* |
| [kick.asm](kick.asm) | Solution: every shot pushes the view up. *(solution of an exercise)* |
| [shoot.asm](shoot.asm) | The player holds a weapon and shoots. |
| [shotgun.asm](shotgun.asm) | Solution: the player begins with a shotgun. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 blast
PS> .\blast.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK092a.md](WEEK092a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [64-weapon.pdf](../textbook/steps/64-weapon.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. The dot product says how far away the target is.
2. The cross product says how far beside the line it stands.
3. A wall in between protects the target.
4. A weapon has a clock.
5. The weapon is drawn last, flat on the glass.

---

## Glossary

|               |                                                   |
| ------------- | ------------------------------------------------- |
| **hitscan**   | A bullet hits in the same moment, without flying. |
| **spread**    | The random angle of a bullet.                     |
| **cooldown**  | The time until something can be used again.       |
| **crosshair** | A mark in the middle of the window.               |

---

## Additional Resources

- [Slides of this week](WEEK092-SLIDES.pdf)
- [Every step in GDB](WEEK092a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/64-weapon.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 91](../WEEK091/WEEK091.md) | [All weeks](../README.md#syllabus) | [Week 93](../WEEK093/WEEK093.md)
