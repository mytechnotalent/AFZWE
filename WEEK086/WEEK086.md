# Week 86: Looking and Walking: Your Feet, Your Head, Your Mouse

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

- Turn two keys into one number
- Walk forward and sideways from an angle
- Explain why games go too fast on a diagonal, and prevent it
- Read the mouse

This week belongs to **Chapter 60: Looking and walking** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 85

Last week was about *Light and Shaders: A Program Inside the Graphics Card*. You should be able to explain these sentences in your own words:

- A shader runs once for every pixel
- The card works on very many pixels at the same time
- Your program sends numbers to the shader as uniforms
- Distance makes things dark
- A shader has mistakes too, so read its messages

---

Until now an eye flew through the map. A game needs somebody who **stands** there: with feet, with a size, with a place. From this chapter on, the player is a body.

---

## Part 1: A body

Everything that stands on the map gets the same struct: the player, each enemy, each barrel.

**`engine/engine.inc`**

```nasm
struc Body                                                      ; what stands on the map, 32 bytes
.x:
  resd      1                                                   ; place from west to east
.y:
  resd      1                                                   ; place from south to north
.z:
  resd      1                                                   ; height of the feet
.angle:
  resd      1                                                   ; where it looks, in degrees
.radius:
  resd      1                                                   ; half of its width
.height:
  resd      1                                                   ; from the feet to the head
.fall:
  resd      1                                                   ; how fast it falls
.pad:
  resd      1                                                   ; fills up to 32 bytes
endstruc
```

The player begins with a radius of 16 and a height of 56. The same function will move all bodies in the next chapter, because all have the same fields at the same places. **A common struct makes common functions possible.**

`Place_Player` looks through the things of the map for the one with the number 1. This is the start, and in the editor it is a green figure. From there come X, Y and the angle.

---

## Part 2: Two keys, one number

W goes forward and S goes back. What if both are held? Then nothing should happen. Here is a way without any jump: `IsKeyDown` gives 0 or 1. Forward minus back is then 1, 0 or −1:

**`engine/player.asm`**

```nasm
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
```

| **Which keys are held?** | **forward** | **back** | **forward − back** |
| ------------------------ | ----------- | -------- | ------------------ |
| none                     |             |          |                    |
| only W                   |             |          |                    |
| only S                   |             |          |                    |
| both                     |             |          |                    |

A pair of keys like this is called an axis. We have three of them: forward, sideways, and turning with the arrow keys.

---

## Part 3: Which way is forward?

You know from chapter 51 that an arrow of length 1 with the angle *a* is (cos *a*, sin *a*). That is forward. And to the right? Turn it by 90 degrees to the right: (sin *a*, −cos *a*).

![Figure](img/WEEK086-FIG01.svg)

*Two arrows, always at a right angle.*

So the way is: forward × first arrow + right × second arrow. This is all that `Walk_Player` calculates:

**`engine/player.asm`**

```nasm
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
```

> **Stop and predict**
>
> W and D are held together. Forward is 1 and right is 1. How long is the arrow now: 1, 2, or something between?

### The diagonal mistake

Pythagoras says: 1<sup>2</sup> + 1<sup>2</sup> = 2, and the root of it is 1.41. So the player would be **41 percent faster** on a diagonal! This mistake was in many old games, also in the first Doom. Good players walked with two keys all the time.

We do it right: measure the arrow, divide by its length, and multiply by the wanted speed. You know this from chapter 52: it is a unit vector.

**`engine/player.asm`**

```nasm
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
```

And if no key is held? Then the length is 0, and we would divide by 0. So this case is tested first.

`Walk_Speed` is 260 units in a second. Multiplied by `Step`, the time of one picture, this makes about 4.3 units at 60 pictures per second. On a slower computer it is more units and fewer pictures. The player is equally quick everywhere.

---

## Part 4: The mouse

`GetMouseDelta` doesn’t tell where the mouse **is**, but how far it has moved since the last picture. A struct with two floats comes back. It has 8 bytes, so Windows returns it in `rax`, both floats side by side. One `mov` stores both.

To the right, the mouse counts up. But angles grow to the left. So the way of the mouse is taken away.

There is one trap, and it was a real mistake in FighterVex. When the window opens, it catches the mouse and puts it into the middle. For `GetMouseDelta` that looks like one huge move, and you would start with your nose on the floor. So the first ten pictures don’t count the mouse at all:

**`engine/player.asm`**

```nasm
  xor       eax, eax                                            ; load no way
  cmp       dword [Pictures], CALM_PICTURES                     ; is this one of the first pictures?
  jae       .Turn_Player_Keys                                   ; no, the mouse counts
  mov       [Mouse], rax                                        ; the mouse jumps when the window catches it
  inc       dword [Pictures]                                    ; count the picture
.Turn_Player_Keys:
```

`Pictures` lies in `.bss`, so it begins with 0. After ten pictures the jump is always taken, and nothing is ever counted again.

Looking up and down is `Eye_Tilt`. It has a limit of 60 degrees, up and down, with one `minss` and one `maxss`. Without it you could turn a somersault.

---

## Part 5: The eye follows

`Set_Eye` puts the eye 41 units above the feet. But not at once! Later you will climb stairs. If the eye jumped by 16 units with each step, you would feel sick. So the eye may climb only with 160 units per second:

**`engine/player.asm`**

```nasm
  movss     xmm0, [Player+Body.z]                               ; load the height of the feet
  addss     xmm0, [Eye_Height]                                  ; here the eye wants to be
  movss     xmm1, [Climb_Speed]                                 ; units in one second
  mulss     xmm1, [Step]                                        ; units in this picture
  addss     xmm1, [Eye+8]                                       ; the highest place for now
  minss     xmm0, xmm1                                          ; not faster than that
  movss     [Eye+8], xmm0                                       ; store the height
```

`minss` is enough for that: take the wanted height or the highest place allowed now, whichever is lower. And downward? There is no limit. If you fall, the eye falls with you.

At the start of the program, the eye lies on the floor and rises for a quarter of a second. It looks as if you stood up.

---

## Part 6: The code of this lesson

**`engine/player.asm`**

```nasm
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
```

The program walks, but nothing stops you yet:

**`WEEK086/walk.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Walls                                               ; draws all walls of the map
extern Drop_Body                                                ; puts a body on the floor at once
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Turn_Player                                              ; turns the player
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Walk", 0                                           ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map.
;
; @details Walls don't stop the player yet.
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
  call      Place_Player                                        ; go to the start
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player go?
  movss     xmm0, [Player+Body.x]                               ; load X
  addss     xmm0, [Move_X]                                      ; go this way
  movss     [Player+Body.x], xmm0                               ; store it
  movss     xmm0, [Player+Body.y]                               ; load Y
  addss     xmm0, [Move_Y]                                      ; go this way
  movss     [Player+Body.y], xmm0                               ; store it
  call      Set_Eye                                             ; the eye follows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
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

![walk](walk.png)

*You are here. The keys W, A, S, D, the arrows and the mouse work.*

> **Try it**
>
> 1. Walk through the wall into the next room. What does the view look like inside of a wall?
> 2. Hold W and S together, then A and D. Then W and D.
> 3. Change `Mouse_Speed` in `player.asm` until the mouse feels right for you.

---

## Part 7: Common mistakes

- **The angle grows in the wrong direction.** If right and left are swapped, look at the order of the two keys of `Read_Axis`.
- **`Step` is forgotten.** Then the player walks 260 units in **each picture**.
- **Division by 0.** Whoever stands still has an arrow of length 0. The result is no number at all, and it eats its way through all other values.
- **Sine and cosine are swapped.** Then W walks to the side as soon as you turn.

See every line of the programs of this chapter at work in [WEEK086a.md](WEEK086a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Which way?

The player looks to the north (90 degrees). Fill in the arrow of the way, still with the length 1.

| **Keys** | **X** | **Y** |
| -------- | ----- | ----- |
| W        |       |       |
| S        |       |       |
| D        |       |       |
| A        |       |       |
| W and S  |       |       |

### 2. How long does it take?

A hall is 780 units long. How many seconds does the player need? How many pictures are that at 60 pictures per second?

### 3. Too fast

A game forgets the division by the length. The speed is 260. How fast is the player with W and D? How far is the player ahead of another one after 10 seconds, if the other one walks straight?

### 4. Be the repair shop

In `broken.asm` you press W, and nothing happens. But the numbers in `Player` do change! Who doesn’t know about it?

![broken](broken.png)

*The player walks, the picture stands still.*

### 5. Run

Write `run.asm`. While the left Shift key (number 340) is held, the player walks twice as fast. Do it with the finished arrow, between `Walk_Player` and the movement.

### 6. Duck

Write `duck.asm`. While the left Ctrl key (341) is held, the eye is only 16 units above the feet. When you let the key go, the eye should rise softly. Who does this for you already?

![duck](duck.png)

*From here, the room is much larger.*

### 7. Compass

Write `compass.asm`. At the top of the window stands the direction as a word, and the angle in degrees. Watch out: the angle of the player isn’t limited. After a few turns it is 1,000 or −800. How do you make a number from 0 to 359 out of it?

### 8. For the game

In good games the view swings a little while you walk. Write `bob.asm`: the way of each picture turns an angle, and its sine moves the eye up and down by 1.2 units. Why is it better to use the **way** and not the time?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. What is an axis?
2. Which arrow points forward, and which one to the right?
3. Why must the arrow of the way be measured?
4. What does `GetMouseDelta` tell?
5. Why does the eye climb slowly?
6. How does the engine find the start of the player?
7. *Chapter 52:* What is a unit vector?
8. *Chapter 48:* Why does every speed get multiplied by the time of the picture?
9. *Chapter 36:* What does `Player+Body.angle` mean?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK086`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK086
```

| Program | What it does |
| --- | --- |
| [bob.asm](bob.asm) | Solution: the head goes up and down with each step. *(solution of an exercise)* |
| [broken.asm](broken.asm) | A program with a mistake: the picture stands still. |
| [compass.asm](compass.asm) | Solution: shows the direction in words and degrees. *(solution of an exercise)* |
| [duck.asm](duck.asm) | Solution: with the Ctrl key you duck. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the eye must follow in every picture. *(solution of an exercise)* |
| [run.asm](run.asm) | Solution: with the Shift key you run. *(solution of an exercise)* |
| [walk.asm](walk.asm) | You walk through the map, and through its walls. |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 bob
PS> .\bob.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK086a.md](WEEK086a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [60-walk.pdf](../textbook/steps/60-walk.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Two keys that are pressed together cancel each other out.
2. Forward is cosine and sine of the angle.
3. Sideways is the same arrow, turned by a quarter.
4. Without a correction the diagonal is too fast.
5. Mouse movement is already a way, so do not multiply it by time.

---

## Glossary

|           |                                                    |
| --------- | -------------------------------------------------- |
| **axis**  | Two keys that work against each other: −1, 0 or 1. |
| **body**  | A thing with place, angle, radius and height.      |
| **delta** | A change since the last time.                      |

---

## Additional Resources

- [Slides of this week](WEEK086-SLIDES.pdf)
- [Every step in GDB](WEEK086a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/60-walk.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 85](../WEEK085/WEEK085.md) | [All weeks](../README.md#syllabus) | [Week 87](../WEEK087/WEEK087.md)
