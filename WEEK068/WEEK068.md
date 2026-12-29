# Week 68: Time, Keys and Movement: The Same Speed on Every Computer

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

- Move things with a speed in pixels per second
- Ask for keys in two different ways
- Use a timer for everything that needs a pause
- Build a jump out of two additions

This week belongs to **Chapter 48: Time, keys and movement** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 67

Last week was about *A Window with raylib: Colors, Layers and Pictures from Data*. You should be able to explain these sentences in your own words:

- A color has four bytes: red, green, blue, alpha
- What is drawn later covers what was there
- A loop can draw a pattern
- A picture is a list of numbers

---

A picture that moves is only many pictures, each one a little different. So moving is easy: change a number, draw again. But how much should the number change? This question has broken many games.

---

## Part 1: Never move per frame

You could write: 5 pixels to the right in every frame. On your computer with 60 frames per second these are 300 pixels per second. On a fast one with 240 frames it is 1,200 pixels, and nobody can hit anything. In the 1980s many games did exactly that. On newer computers they ran so fast that nobody could play them.

The right way uses the rule from physics: **way = speed × time.** The speed is given in pixels per second. And how much time has passed? `GetFrameTime` tells us. It returns the seconds since the last frame, as a float in `xmm0`. For 60 frames this is about 0.0167. Programmers call it delta time.

**`WEEK068/order.asm`**

```nasm
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  addss     xmm0, [Left]                                        ; add it to the place
  movss     [Left], xmm0                                        ; keep the place
```

| **Frames per second** | **Delta time** | **Way per frame** | **Way in one second** |
| --------------------- | -------------- | ----------------- | --------------------- |
| 30                    | 0.0333         | 6.67              | 200                   |
| 60                    | 0.0167         | 3.33              | 200                   |
| 240                   | 0.0042         | 0.83              | 200                   |

The last column is always the same. That is what we wanted. And you see why the place must be a float: 0.83 of a pixel is no whole number, but it must not get lost. Only for drawing do we cut it:

**`WEEK068/order.asm`**

```nasm
  cvttss2si ecx, [Left]                                         ; column in whole pixels
  mov       edx, 180                                            ; row
  mov       r8d, 40                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw it
```

---

## Part 2: A ball that bounces

At the edge the ball turns around. Its speed changes the sign: 300 becomes −300. The way is negative then, and the ball flies to the left.

**`WEEK068/ball.asm`**

```nasm
  ucomiss   xmm0, xmm1                                          ; is the ball too far left?
  jb        .main_Bounce                                        ; yes, turn around
  ucomiss   xmm0, [Edge]                                        ; is it too far right?
  jbe       .main_Keep                                          ; no, all is well
.main_Bounce:
  maxss     xmm0, xmm1                                          ; not farther than the left edge
  minss     xmm0, [Edge]                                        ; not farther than the right edge
  subss     xmm1, [Speed]                                       ; 0 minus the speed
  movss     [Speed], xmm1                                       ; turns it around
.main_Keep:
```

> **Watch out**
>
> Put the ball back to the edge **before** you turn it around. Otherwise it may still be outside in the next frame. Then it turns around again, and again, and shakes at the edge for ever.

`maxss` keeps the larger one of two floats, `minss` the smaller one. Together they hold a number between two limits, without a single jump. You will see this pair very often.

### `minss`: *minimum scalar single*

Keeps the smaller one of two floats.

**Flags it changes:** none.

In memory:

```nasm
Ball:
  dd        830.0                                               ; outside on the right
Inside:
  dd        120.0                                               ; inside
Edge:
  dd        800.0                                               ; the edge of the window
```

**`WEEK068/steps/minss.asm`**

```nasm
  movss     xmm0, [Ball]                                        ; load the place of the ball
  minss     xmm0, [Edge]                                        ; compare with the edge
  movss     xmm0, [Inside]                                      ; load another place
  minss     xmm0, [Edge]                                        ; compare with the edge
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `Ball:`                | A name for the memory that follows. In the code, `Ball` is the address of its first byte, and `[Ball]` is what lies there. |
| 22       | `dd 830.0`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Inside:`              | A name for the memory that follows. In the code, `Inside` is the address of its first byte, and `[Inside]` is what lies there. |
| 24       | `dd 120.0`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 25       | `Edge:`                | A name for the memory that follows. In the code, `Edge` is the address of its first byte, and `[Edge]` is what lies there. |
| 26       | `dd 800.0`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 43       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 44       | `movss xmm0, [Ball]`   | It reads a float (4 bytes) from the memory at the place that is called `Ball` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 45       | `minss xmm0, [Edge]`   | It compares the float in `xmm0` with the number in memory at the place that is called `Edge`, and keeps the smaller one in `xmm0`. There is no jump. No flag changes. |
| 46       | `movss xmm0, [Inside]` | It reads a float (4 bytes) from the memory at the place that is called `Inside` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 47       | `minss xmm0, [Edge]`   | It compares the float in `xmm0` with the number in memory at the place that is called `Edge`, and keeps the smaller one in `xmm0`. There is no jump. No flag changes. |
| 48       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 68 minss
```

| **Step** | **Instruction**        | **`xmm0`** |
| -------- | ---------------------- | ---------- |
|          | at `main`              | `?`        |
| 1        | `movss xmm0, [Ball]`   | `830`      |
| 2        | `minss xmm0, [Edge]`   | `800`      |
| 3        | `movss xmm0, [Inside]` | `120`      |
| 4        | `minss xmm0, [Edge]`   | `120`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff601431458 <main+8>:  minss  xmm0,DWORD PTR [rip+0x1ba8]        # 0x7ff601433008 <Edge>
(gdb) print $xmm0.v4_float
$1 = {830, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {800, 0, 0, 0}
```

**Look:** 830 is larger than 800, so the result is 800. And 120 is smaller, so it stays 120. A border in a single step, without a jump.

**In a game:** The ball never leaves the window on the right.

### `maxss`: *maximum scalar single*

Keeps the larger one of two floats.

**Flags it changes:** none.

In memory:

```nasm
Ball:
  dd        830.0                                               ; outside on the right
Inside:
  dd        120.0                                               ; inside
Edge:
  dd        800.0                                               ; the edge of the window
```

**`WEEK068/steps/maxss.asm`**

```nasm
  movss     xmm0, [Ball]                                        ; load the place of the ball
  maxss     xmm0, [Edge]                                        ; compare with the edge
  movss     xmm0, [Inside]                                      ; load another place
  maxss     xmm0, [Edge]                                        ; compare with the edge
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**               | **What it does**                                             |
| -------- | ---------------------- | ------------------------------------------------------------ |
| 21       | `Ball:`                | A name for the memory that follows. In the code, `Ball` is the address of its first byte, and `[Ball]` is what lies there. |
| 22       | `dd 830.0`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Inside:`              | A name for the memory that follows. In the code, `Inside` is the address of its first byte, and `[Inside]` is what lies there. |
| 24       | `dd 120.0`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 25       | `Edge:`                | A name for the memory that follows. In the code, `Edge` is the address of its first byte, and `[Edge]` is what lies there. |
| 26       | `dd 800.0`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 43       | `.main_Steps:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 44       | `movss xmm0, [Ball]`   | It reads a float (4 bytes) from the memory at the place that is called `Ball` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 45       | `maxss xmm0, [Edge]`   | It compares the float in `xmm0` with the number in memory at the place that is called `Edge`, and keeps the larger one in `xmm0`. There is no jump. No flag changes. |
| 46       | `movss xmm0, [Inside]` | It reads a float (4 bytes) from the memory at the place that is called `Inside` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 47       | `maxss xmm0, [Edge]`   | It compares the float in `xmm0` with the number in memory at the place that is called `Edge`, and keeps the larger one in `xmm0`. There is no jump. No flag changes. |
| 48       | `ret`                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 68 maxss
```

| **Step** | **Instruction**        | **`xmm0`** |
| -------- | ---------------------- | ---------- |
|          | at `main`              | `?`        |
| 1        | `movss xmm0, [Ball]`   | `830`      |
| 2        | `maxss xmm0, [Edge]`   | `830`      |
| 3        | `movss xmm0, [Inside]` | `120`      |
| 4        | `maxss xmm0, [Edge]`   | `800`      |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7f2311468 <main+24>:  maxss  xmm0,DWORD PTR [rip+0x1b98]        # 0x7ff7f2313008 <Edge>
(gdb) print $xmm0.v4_float
$1 = {120, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {800, 0, 0, 0}
```

**Look:** 830 stays, 120 becomes 800. With 0 as the edge you keep a ball from leaving on the left.

**In a game:** Health and places never go below their lowest value.

---

## Part 3: Asking for keys

In the terminal the program stood still until somebody pressed Enter. A game can’t do that. It asks in every frame: **is this key down right now?** raylib has two questions:

| **Function**   | **Says yes**                         | **Good for**           |
| -------------- | ------------------------------------ | ---------------------- |
| `IsKeyDown`    | in every frame while the key is held | walking, driving       |
| `IsKeyPressed` | only in the first frame              | opening a door, a menu |

> **Stop and predict**
>
> Somebody presses the space bar three times, each time for about a quarter of a second. How often does each function say yes?

![press](press.png)

*Above: each frame with the key down. Below: each new press.*

Each key has a number. `RIGHT` is 262, `LEFT` is 263, `DOWN` is 264, `UP` is 265 and the space bar is 32. Letters have the number of their capital letter in ASCII, so W is 87.

### Two keys make a direction

One function turns two keys into −1, 0 or 1. It uses that yes is 1 and no is 0: **forward minus back.**

**`WEEK068/steer.asm`**

```nasm
  call      IsKeyDown                                           ; is the first key down?
  movzx     r12d, al                                            ; keep the answer, 0 or 1
  mov       ecx, ebx                                            ; load the second key
  call      IsKeyDown                                           ; is it down?
  movzx     eax, al                                             ; make it a dword
  sub       eax, r12d                                           ; forward minus back
  cvtsi2ss  xmm0, eax                                           ; make it a float
```

If somebody holds both keys, the answer is 1 − 1 = 0, and the player stands still. No special case is needed. Then the place changes by direction × speed × time:

**`WEEK068/steer.asm`**

```nasm
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  mulss     xmm0, [Side]                                        ; times the direction
  addss     xmm0, [Left]                                        ; add it to the place
  xorps     xmm1, xmm1                                          ; the first edge is 0
  maxss     xmm0, xmm1                                          ; not farther than that
  minss     xmm0, [Last_Left]                                   ; not farther than the last edge
  movss     [Left], xmm0                                        ; keep the place
```

**`WEEK068/steer.asm`**

```nasm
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
LEFT                          equ 263                           ; number of the key
RIGHT                         equ 262                           ; number of the key
UP                            equ 265                           ; number of the key
DOWN                          equ 264                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Steer", 0                                          ; title of the window
Left:
  dd        300.0                                               ; column of the player
Top:
  dd        180.0                                               ; row of the player
Speed:
  dd        240.0                                               ; pixels per second
Last_Left:
  dd        600.0                                               ; last column that is allowed
Last_Top:
  dd        360.0                                               ; last row that is allowed

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Side:
  resd      1                                                   ; direction to the side
Upward:
  resd      1                                                   ; direction up or down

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
; @brief   Moves the player as long as a key is held.
;
; @details Each direction is minus 1, 0 or 1.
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
  mov       ecx, LEFT                                           ; load the first key
  mov       edx, RIGHT                                          ; load the second key
  call      Read_Axis                                           ; which direction?
  movss     [Side], xmm0                                        ; keep it
  mov       ecx, UP                                             ; load the first key
  mov       edx, DOWN                                           ; load the second key
  call      Read_Axis                                           ; which direction?
  movss     [Upward], xmm0                                      ; keep it
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  mulss     xmm0, [Side]                                        ; times the direction
  addss     xmm0, [Left]                                        ; add it to the place
  xorps     xmm1, xmm1                                          ; the first edge is 0
  maxss     xmm0, xmm1                                          ; not farther than that
  minss     xmm0, [Last_Left]                                   ; not farther than the last edge
  movss     [Left], xmm0                                        ; keep the place
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  mulss     xmm0, [Upward]                                      ; times the direction
  addss     xmm0, [Top]                                         ; add it to the place
  xorps     xmm1, xmm1                                          ; the first edge is 0
  maxss     xmm0, xmm1                                          ; not farther than that
  minss     xmm0, [Last_Top]                                    ; not farther than the last edge
  movss     [Top], xmm0                                         ; keep the place
  cvttss2si ecx, [Left]                                         ; column in whole pixels
  cvttss2si edx, [Top]                                          ; row in whole pixels
  mov       r8d, 40                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the player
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

```powershell
PS> nasm -f win64 steer.asm
PS> gcc steer.obj -o steer.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> .\steer.exe
```

---

## Part 4: Timers

A gun shoots five times per second, not sixty times. So after each shot there must be a pause. A timer is just a float that runs down to 0:

**`WEEK068/shoot.asm`**

```nasm
  movss     xmm1, [Pause_Left]                                  ; load the timer
  subss     xmm1, xmm0                                          ; the time goes by
  xorps     xmm0, xmm0                                          ; load 0
  maxss     xmm1, xmm0                                          ; not below 0
  movss     [Pause_Left], xmm1                                  ; keep it
  mov       ecx, SPACE                                          ; load the key
  call      IsKeyDown                                           ; is it held down?
  test      al, al                                              ; is the answer no?
  jz        .main_Draw                                          ; yes, no shot
  xorps     xmm0, xmm0                                          ; load 0
  ucomiss   xmm0, [Pause_Left]                                  ; is the timer at 0?
  jne       .main_Draw                                          ; no, wait
  call      Shoot                                               ; shoot
  movss     xmm0, [Pause_Full]                                  ; load the full time
  movss     [Pause_Left], xmm0                                  ; the timer starts again
.main_Draw:
```

If the timer is 0, shooting is allowed. After a shot it is set to 0.2 again. Doors that close by themselves, monsters that think before they attack, text that disappears: all of these are timers.

![shoot](shoot.png)

![jump](jump.png)

*Shots with a pause of 0.2 seconds, and a jump.*

The bullets are in a list with eight places, as you did it in chapter 38. A row of 0 means that the place is free.

---

## Part 5: Jumping

What happens in a jump? At the start you get a speed upward. From then on gravity pulls: **in each second the speed grows by the same amount, downward.** First you are fast, then slower, for a moment you stand still in the air, and then you fall faster and faster. For all of this two additions are enough:

**`WEEK068/jump.asm`**

```nasm
  movss     xmm1, [Gravity]                                     ; load the gravity
  mulss     xmm1, xmm0                                          ; times the time
  addss     xmm1, [Speed]                                       ; the speed changes
  movss     [Speed], xmm1                                       ; keep it
  mulss     xmm1, xmm0                                          ; the way in this picture
  addss     xmm1, [Top]                                         ; the place changes
```

1. speed = speed + gravity × time
2. place = place + speed × time

You know the same calculation from the falling stone in chapter 43. Because y goes down on the screen, a jump begins with a **negative** speed, −520. How long does it take? Gravity takes 1,200 away each second, so after 520 / 1,200 = 0.43 seconds the highest point is reached. After 0.87 seconds the player stands on the ground again.

> **Look deeper**
>
> Small steps are not quite exact, because the speed changes during the step, too. With 30 frames the jump is a little different from the one with 240 frames. For many games that is good enough. Where it must be exact, the game world always runs in steps of the same length, for example 60 per second, no matter how often is drawn. The original Doom did this, with 35 steps per second.

### `rdtsc`: *read time-stamp counter*

Reads a counter that the processor increases billions of times per second. The upper half goes into `edx`, the lower half into `eax`.

**Flags it changes:** none.

**`WEEK068/steps/rdtsc.asm`**

```nasm
  mov       ebx, 0                                              ; the answer, for now
  rdtsc                                                         ; read the clock of the processor
  mov       ecx, eax                                            ; keep the lower half
  rdtsc                                                         ; read it again
  sub       eax, ecx                                            ; how much time is gone?
  setnz     bl                                                  ; write 1 if it is not 0
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov ebx, 0`   | It puts the number 0 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 31       | `rdtsc`        | It reads the clock of the processor, a number that counts very fast. The lower half goes into `eax`, the upper half into `edx`. |
| 32       | `mov ecx, eax` | It copies the number in `eax` into `ecx`. `eax` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 33       | `rdtsc`        | It reads the clock of the processor, a number that counts very fast. The lower half goes into `eax`, the upper half into `edx`. |
| 34       | `sub eax, ecx` | It subtracts the number in `ecx` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 35       | `setnz bl`     | It writes 1 into `bl` if the result was not 0 (ZF is 0), and 0 if not. No flag changes. |
| 36       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 68 rdtsc
```

| **Step** | **Instruction** | **`eax`** | **`ecx`** | **`ZF`** | **`bl`** |
| -------- | --------------- | --------- | --------- | -------- | -------- |
|          | at `main`       | `?`       | `?`       | `?`      | `?`      |
| 1        | `mov ebx, 0`    | `?`       | `?`       | `?`      | `0`      |
| 2        | `rdtsc`         | `?`       | `?`       | `?`      | `0`      |
| 3        | `mov ecx, eax`  | `?`       | `?`       | `?`      | `0`      |
| 4        | `rdtsc`         | `?`       | `?`       | `?`      | `0`      |
| 5        | `sub eax, ecx`  | `?`       | `?`       | `0`      | `0`      |
| 6        | `setnz bl`      | `?`       | `?`       | `0`      | `1`      |

Step 6 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7fa11145d <main+13>:  setne  bl
(gdb) info registers ebx
ebx            0x0                 0
(gdb) stepi

(gdb) info registers ebx
ebx            0x1                 1
```

**Look:** Question marks everywhere: the numbers are different every time you run it. Only one thing is sure. Between two readings some time went by, so the difference is not 0.

**In a game:** You used it in chapter 10 to measure how slow memory is.

---

## Part 6: The code of this lesson

**`WEEK068/steer.asm`**

```nasm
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
LEFT                          equ 263                           ; number of the key
RIGHT                         equ 262                           ; number of the key
UP                            equ 265                           ; number of the key
DOWN                          equ 264                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Steer", 0                                          ; title of the window
Left:
  dd        300.0                                               ; column of the player
Top:
  dd        180.0                                               ; row of the player
Speed:
  dd        240.0                                               ; pixels per second
Last_Left:
  dd        600.0                                               ; last column that is allowed
Last_Top:
  dd        360.0                                               ; last row that is allowed

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Side:
  resd      1                                                   ; direction to the side
Upward:
  resd      1                                                   ; direction up or down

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
; @brief   Moves the player as long as a key is held.
;
; @details Each direction is minus 1, 0 or 1.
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
  mov       ecx, LEFT                                           ; load the first key
  mov       edx, RIGHT                                          ; load the second key
  call      Read_Axis                                           ; which direction?
  movss     [Side], xmm0                                        ; keep it
  mov       ecx, UP                                             ; load the first key
  mov       edx, DOWN                                           ; load the second key
  call      Read_Axis                                           ; which direction?
  movss     [Upward], xmm0                                      ; keep it
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  mulss     xmm0, [Side]                                        ; times the direction
  addss     xmm0, [Left]                                        ; add it to the place
  xorps     xmm1, xmm1                                          ; the first edge is 0
  maxss     xmm0, xmm1                                          ; not farther than that
  minss     xmm0, [Last_Left]                                   ; not farther than the last edge
  movss     [Left], xmm0                                        ; keep the place
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  mulss     xmm0, [Upward]                                      ; times the direction
  addss     xmm0, [Top]                                         ; add it to the place
  xorps     xmm1, xmm1                                          ; the first edge is 0
  maxss     xmm0, xmm1                                          ; not farther than that
  minss     xmm0, [Last_Top]                                    ; not farther than the last edge
  movss     [Top], xmm0                                         ; keep the place
  cvttss2si ecx, [Left]                                         ; column in whole pixels
  cvttss2si edx, [Top]                                          ; row in whole pixels
  mov       r8d, 40                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the player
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

> **Try it**
>
> 1. Set `SetTargetFPS` in `ball` to 20 and then to 144. What changes, and what stays the same?
> 2. Give the ball a second speed for up and down.
> 3. Make the gravity of the moon: about one sixth. Is the jump six times higher?

---

## Part 7: Common mistakes

- **Moving without delta time.** It looks right on your computer, and only there.
- **`GetFrameTime` is called, and then another function.** `xmm0` is volatile. Store the time first.
- **A float is given to `DrawRectangle`.** It wants whole numbers. Use `cvttss2si`.
- **`test eax, eax` after `IsKeyDown`.** Only `al` holds the answer. The rest may be garbage.

See every line of the programs of this chapter at work in [WEEK068a.md](WEEK068a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. How far?

A car drives 180 pixels per second. How far does it move in one frame with 60 frames per second? And with 30? How many frames does it need for 90 pixels in both cases?

### 2. Down or pressed?

Which of the two functions do you take for: running, throwing one bomb, pausing the game, braking, typing a letter of a name?

### 3. Trace the jump

The time step is 0.1, the gravity is 1,000, the speed at the start is −300 and the row is 200. First the speed changes, then the place. Fill the table for six steps. In which step does the player begin to fall?

| **step** | **speed**        | **row**          |
| -------- | ---------------- | ---------------- |
| 1        | −200             | 180              |
| 2        | −100             | 170              |
| 3        | \_\_\_\_\_\_\_\_ | \_\_\_\_\_\_\_\_ |
| 4        | \_\_\_\_\_\_\_\_ | \_\_\_\_\_\_\_\_ |
| 5        | \_\_\_\_\_\_\_\_ | \_\_\_\_\_\_\_\_ |
| 6        | \_\_\_\_\_\_\_\_ | \_\_\_\_\_\_\_\_ |

### 4. Put the lines in order

The box moves to the right.

```nasm
[  ]  addss     xmm0, [Left]
[  ]  call      GetFrameTime
[  ]  movss     [Left], xmm0
[  ]  mulss     xmm0, [Speed]
```

### 5. Be the repair shop

The box should stand at column 100, but nobody can see it. `Left` is `dd 100.0`. Where does it stand really?

**`WEEK068/broken.asm`**

```nasm
  mov       ecx, [Left]                                         ; load the column
  mov       edx, 180                                            ; top edge
  mov       r8d, 40                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GREEN                               ; color
  call      DrawRectangle                                       ; draw the box
```

### 6. Slanted is too fast

Whoever holds two arrow keys moves 1 to the side **and** 1 up. That is 1.41 in total, by the rule of Pythagoras. Repair this in `diagonal.asm`. If both directions are used, multiply both by 0.7071. In old games players used this mistake to run faster.

### 7. Follow me

A red guard should always walk straight to the player, but slower. Write `chase.asm`. Calculate the way to the player, divide it by the distance, and you have a direction with the length 1. What happens if the distance is 0?

### 8. Press space

A text should blink: a quarter of a second on, a quarter of a second off. Write `blink.asm` with `GetTime`. It returns the seconds since the start as a **double**. Hint: count quarters and look at the lowest bit.

### 9. For the game

Build a sliding door like in Doom in `door.asm`. Space opens it. It moves up with 200 pixels per second, waits one second and moves down again. The door has four **states**: closed, opening, open and closing. Draw them as four circles on paper first, with arrows between them. What makes each arrow happen? Such a drawing is called a *state machine*, and nearly every enemy in a game is one.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. What does `GetFrameTime` return?
2. How do you calculate the way in one frame?
3. Why is the place of a thing a float?
4. What is the difference between `IsKeyDown` and `IsKeyPressed`?
5. How does a timer work?
6. Which two lines make a jump?
7. *Chapter 43:* Which jump do you use after `ucomiss` for “larger”?
8. *Chapter 47:* In which direction does y grow?
9. *Chapter 27:* Which xmm registers can you trust after a call?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK068`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK068
```

| Program | What it does |
| --- | --- |
| [ball.asm](ball.asm) | A ball flies through the window and bounces. |
| [blink.asm](blink.asm) | Solution: a text that blinks twice per second. *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [chase.asm](chase.asm) | Solution: a guard follows the player. *(solution of an exercise)* |
| [diagonal.asm](diagonal.asm) | Solution: the same speed in every direction. *(solution of an exercise)* |
| [door.asm](door.asm) | Solution: a door that opens, waits and closes. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [jump.asm](jump.asm) | A box jumps and falls down again. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. |
| [press.asm](press.asm) | Two ways to ask for a key. |
| [shoot.asm](shoot.asm) | Shoots five times per second while space is held. |
| [steer.asm](steer.asm) | The arrow keys move a box. |

A program with a window needs the library raylib, too:

```powershell
PS> nasm -f win64 ball.asm
PS> gcc ball.obj -o ball.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> .\ball.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK068a.md](WEEK068a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [48-time.pdf](../textbook/steps/48-time.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Never move by a fixed step per frame.
2. way = speed times time of the frame.
3. Held down and just pressed are two questions.
4. A timer counts down with the frame time.
5. Gravity changes the speed, the speed changes the place.

---

## Glossary

|                   |                                                              |
| ----------------- | ------------------------------------------------------------ |
| **delta time**    | The seconds since the last frame.                            |
| **timer**         | A number that runs down to 0.                                |
| **gravity**       | A change of the speed, downward, that is always the same.    |
| **state machine** | A thing that is always in one of several states, with rules for the changes. |

---

## Additional Resources

- [Slides of this week](WEEK068-SLIDES.pdf)
- [Every step in GDB](WEEK068a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/48-time.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 67](../WEEK067/WEEK067.md) | [All weeks](../README.md#syllabus) | [Week 69](../WEEK069/WEEK069.md)
