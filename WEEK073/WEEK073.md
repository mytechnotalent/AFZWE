# Week 73: Angles, Sine and Cosine: Calculating Them Yourself and Going Back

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

- Say every direction with one number
- Explain sine and cosine with a circle
- Calculate a sine with nothing but plus and times
- Find the angle from an enemy to the player

This week belongs to **Chapter 51: Angles, sine and cosine from zero** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 72

Last week was about *Angles, Sine and Cosine: One Number for Every Direction*. You should be able to explain these sentences in your own words:

- An angle is one number for a direction
- Cosine is the way to the side, sine is the way up
- Both stay between minus 1 and 1
- 360 degrees are the same as 2 times pi

---

## Part 1: How can a processor calculate this?

There is no instruction `sine` among the SSE instructions. The processor can only add, subtract, multiply, divide and take roots. So where does 0.5 come from?

First we need another unit. A radian measures an angle by the **way along the edge** of the circle with radius 1. The whole edge is 2 × π long, about 6.2832. So 360 degrees are 6.2832 radians, and to get radians you multiply degrees by π / 180, that is 0.017453.

Now look at a very small angle. The way along the edge and the way to the north are nearly the same. **So for a small angle the sine is nearly the angle itself** (in radians). For a larger one that is too much, because the circle bends away. So something must be taken away. That is then a little too much, so something is added again:

sine(𝑥)=𝑥−𝑥36+𝑥5120−𝑥75040+𝑥9362880−…

This is called a series. It never ends, but each part is much smaller than the one before. For 90 degrees, x is 1.5708:

| **Parts** | **Result** | **Too much or too little by** |
| --------- | ---------- | ----------------------------- |
| 1         | 1.57080    | 0.57080                       |
| 2         | 0.92483    | 0.07517                       |
| 3         | 1.00452    | 0.00452                       |
| 4         | 0.99984    | 0.00016                       |
| 5         | 1.00000    | 0.000004                      |

Five parts are enough: a float can’t show much more. Where do 6, 120 and 5040 come from? They are 1×2×3, then 1×2×3×4×5, and so on. You calculated them in chapter 30. Why the series is right is a beautiful story from the mathematics called *calculus*. You will hear it in some years. Until then you can do what every engineer does: **test it.**

### Clever multiplying

x<sup>9</sup> looks like a lot of work. But with a trick, one multiplication per part is enough. Take x out of every part. Then only squares are left, and you can calculate from the inside to the outside. With s = x × x:

> sine = x · (1 + s · (−1/6 + s · (1/120 + s · (−1/5040 + s · 1/362880))))

Read the code from top to bottom, and you read this line from the inside to the outside. The five numbers lie in the table `Series`:

**`engine/angle.asm`**

```nasm
.Sine_Series:
  mulss     xmm0, [To_Radians]                                  ; from degrees to radians
  movaps    xmm2, xmm0                                          ; copy it
  mulss     xmm2, xmm2                                          ; its square
  movss     xmm1, [Series]                                      ; begin with the smallest number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+4]                                    ; plus the next number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+8]                                    ; plus the next number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+12]                                   ; plus the next number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+16]                                   ; plus the last number
  mulss     xmm0, xmm1                                          ; times the angle
  ret                                                           ; return to caller
```

### First make the angle small

The series is only good for small angles. For 720 degrees it would be nonsense. So the first half of `Sine` finds a small angle with the same sine:

1. **Take away full turns.** The angle times 1/360 is the number of turns. `cvtss2si` rounds it to the nearest whole number. Take away so many turns. Now the angle lies between −180 and 180.
2. **Fold the circle.** Look at the picture with the wave: 100 degrees is as high as 80, and 150 as high as 30. So above 90 degrees, take 180 minus the angle. Below −90 it is the same, with −180.

**`engine/angle.asm`**

```nasm
.Sine_Start:
  movaps    xmm1, xmm0                                          ; copy the angle
  mulss     xmm1, [Per_Turn]                                    ; how many turns are that?
  cvtss2si  eax, xmm1                                           ; the nearest whole number
  cvtsi2ss  xmm1, eax                                           ; make it a float again
  mulss     xmm1, [Turn]                                        ; as degrees
  subss     xmm0, xmm1                                          ; take them away: -180 to 180
  movss     xmm2, [Half]                                        ; load 180
  comiss    xmm0, [Quarter]                                     ; compare with 90
  ja        .Sine_Mirror                                        ; branch if it is more
  xorps     xmm3, xmm3                                          ; load 0
  subss     xmm3, xmm2                                          ; it is -180 now
  movaps    xmm2, xmm3                                          ; the mirror for the other end
  addss     xmm3, [Quarter]                                     ; it is -90 now
  comiss    xmm0, xmm3                                          ; compare with -90
  jae       .Sine_Series                                        ; branch if it is not less
.Sine_Mirror:
  subss     xmm2, xmm0                                          ; 180 or -180, minus the angle
  movaps    xmm0, xmm2                                          ; this one has the same sine
.Sine_Series:
```

And the cosine? Look at the circle and turn your head by 90 degrees: east becomes north. **The cosine is the sine of an angle that is 90 degrees larger.** So `Cosine` needs just two lines:

**`engine/angle.asm`**

```nasm
.Cosine_Turn:
  addss     xmm0, [Quarter]                                     ; add 90 degrees
  jmp       Sine                                                ; its ret goes to our caller
```

Why `jmp` and not `call`? There is nothing left to do after `Sine`. With `call` we would come back here only to say `ret`. With `jmp`, the `ret` of `Sine` goes directly to the one who called `Cosine`. The top of the stack still holds **their** address. This is a tail call.

### `andps`: *and, for all lanes*

Works like `and`, on all 128 bits. The mask lies in memory, at a multiple of 16.

**Flags it changes:** none.

In memory:

```nasm
  align     16                                                  ; andps needs a multiple of 16
NoSign:
  dd        0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF      ; all bits but the sign
Angle:
  dd        -2.5                                                ; a number below zero
```

**`WEEK073/steps/andps.asm`**

```nasm
  movss     xmm0, [Angle]                                       ; load a number below zero
  andps     xmm0, [NoSign]                                      ; clear the highest bit
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                            | **What it does**                                             |
| -------- | --------------------------------------------------- | ------------------------------------------------------------ |
| 21       | `align 16`                                          | It leaves bytes empty until the address is divisible by 16.  |
| 22       | `NoSign:`                                           | A name for the memory that follows. In the code, `NoSign` is the address of its first byte, and `[NoSign]` is what lies there. |
| 23       | `dd 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF` | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 24       | `Angle:`                                            | A name for the memory that follows. In the code, `Angle` is the address of its first byte, and `[Angle]` is what lies there. |
| 25       | `dd -2.5`                                           | It writes a number into memory. `dd` means 4 bytes for each number. |
| 42       | `.main_Steps:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 43       | `movss xmm0, [Angle]`                               | It reads a float (4 bytes) from the memory at the place that is called `Angle` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 44       | `andps xmm0, [NoSign]`                              | It works on all 128 bits: it keeps only the bits where the number in memory at the place that is called `NoSign` has a 1. That is how you cut off the sign of a float. No flag changes. |
| 45       | `ret`                                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 73 andps
```

|          |                        |            |                           |
| -------- | ---------------------- | ---------- | ------------------------- |
| **Step** | **Instruction**        | **`xmm0`** | **`xmm0`**<br>bits in hex |
|          | at `main`              | `?`        | `?`                       |
| 1        | `movss xmm0, [Angle]`  | `-2.5`     | `0xC0200000`              |
| 2        | `andps xmm0, [NoSign]` | `2.5`      | `0x40200000`              |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6ae451458 <main+8>:  andps  xmm0,XMMWORD PTR [rip+0x1ba1]        # 0x7ff6ae453000 <__data_start__>
(gdb) print $xmm0.v4_float
$1 = {-2.5, 0, 0, 0}
(gdb) stepi

(gdb) print $xmm0.v4_float
$2 = {2.5, 0, 0, 0}
```

**Look:** The sign of a float is its highest bit. The mask `0x7FFFFFFF` clears it, and −2.5 becomes 2.5. `0xC0200000` became `0x40200000`.

**In a game:** A distance without a sign.

---

## Part 2: The other way around

An enemy wants to look at the player. It knows the way: so many units to the east, so many to the north. It wants the **angle**. This is the question of `Angle_Of`.

Again the trick is to make the problem small. Look at the circle with 8 pieces of cake:

![Figure](img/WEEK073-FIG01.svg)

*Every direction can be mirrored into the green piece.*

1. **Forget the signs** with `andps`, as in chapter 43. Now the direction lies in the upper right quarter.
2. **Divide the shorter one by the longer one.** This number is the **slope**. It lies between 0 and 1, and the angle between 0 and 45 degrees.
3. **Calculate the angle** from the slope.
4. **Undo the mirrors:** was Y the longer one? Then take 90 minus the angle. Did X go to the west? Then 180 minus it. Did Y go to the south? Then 360 minus it.

For step 3 there is a series, too, but a slow one. We don’t need so much. An enemy that looks wrong by a quarter of a degree is good enough, nobody can see it. So a curve with only two numbers does the work. If the slope is m, then the angle is about

> m · (60.64 − 15.64 · m)

Check it: for m = 0 it is 0, for m = 1 it is 45. Both ends are exact, and in between it is wrong by 0.22 degrees at most. **To know how exact a result must be is part of good engineering.** The answer isn’t always “as exact as possible”.

**`engine/angle.asm`**

```nasm
.Angle_Of_Start:
  movaps    xmm2, xmm0                                          ; copy X
  andps     xmm2, [No_Sign]                                     ; without its sign
  movaps    xmm3, xmm1                                          ; copy Y
  andps     xmm3, [No_Sign]                                     ; without its sign
  movaps    xmm4, xmm2                                          ; copy X
  maxss     xmm4, xmm3                                          ; the longer one
  xorps     xmm5, xmm5                                          ; load 0
  comiss    xmm4, xmm5                                          ; is there a direction at all?
  je        .Angle_Of_None                                      ; branch if both are 0
  movaps    xmm5, xmm2                                          ; copy X
  minss     xmm5, xmm3                                          ; the shorter one
  divss     xmm5, xmm4                                          ; shorter by longer: 0 to 1
  movaps    xmm4, xmm5                                          ; copy the slope
  mulss     xmm4, [Slope_2]                                     ; the part that bends the curve
  subss     xmm4, [Slope_1]                                     ; minus the straight part
  mulss     xmm5, xmm4                                          ; the angle, but below zero
  xorps     xmm4, xmm4                                          ; load 0
  subss     xmm4, xmm5                                          ; now from 0 to 45
  movaps    xmm5, xmm4                                          ; back into its place
  comiss    xmm3, xmm2                                          ; is Y the longer one?
  jbe       .Angle_Of_West                                      ; branch if not
  movss     xmm4, [Quarter]                                     ; load 90
  subss     xmm4, xmm5                                          ; count from the other side
  movaps    xmm5, xmm4                                          ; 45 to 90
.Angle_Of_West:
```

---

## Part 3: The code of this lesson

The second part of your engine. Put it into the folder `engine`:

**`engine/angle.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

global Cosine                                                   ; calculates the cosine of an angle
global Sine                                                     ; calculates the sine of an angle
global Angle_Of                                                 ; finds the angle of a direction

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Per_Turn:
  dd        0.0027777778                                        ; one divided by 360
Turn:
  dd        360.0                                               ; degrees of a full turn
Half:
  dd        180.0                                               ; degrees of half a turn
Quarter:
  dd        90.0                                                ; degrees of a quarter
To_Radians:
  dd        0.017453293                                         ; pi divided by 180
Series:
  dd        2.7557319e-6                                        ; 1 divided by 9!
  dd        -1.984127e-4                                        ; -1 divided by 7!
  dd        8.3333333e-3                                        ; 1 divided by 5!
  dd        -0.16666667                                         ; -1 divided by 3!
  dd        1.0                                                 ; 1 divided by 1!
Slope_1:
  dd        60.64                                               ; first number of the curve
Slope_2:
  dd        15.64                                               ; second number of the curve
  align     16                                                  ; andps needs a multiple of 16
No_Sign:
  times     4 dd 0x7FFFFFFF                                     ; all bits but the sign

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates the cosine of an angle.
;
; @details It is the sine a quarter turn further.
;
; @param   xmm0  angle in degrees
; @retval  xmm0  number from -1 to 1
;
Cosine:
.Cosine_Turn:
  addss     xmm0, [Quarter]                                     ; add 90 degrees
  jmp       Sine                                                ; its ret goes to our caller

;
; @brief   Calculates the sine of an angle.
;
; @details First the angle comes between -90 and 90, then five numbers do it.
;
; @param   xmm0  angle in degrees
; @retval  xmm0  number from -1 to 1
;
Sine:
.Sine_Start:
  movaps    xmm1, xmm0                                          ; copy the angle
  mulss     xmm1, [Per_Turn]                                    ; how many turns are that?
  cvtss2si  eax, xmm1                                           ; the nearest whole number
  cvtsi2ss  xmm1, eax                                           ; make it a float again
  mulss     xmm1, [Turn]                                        ; as degrees
  subss     xmm0, xmm1                                          ; take them away: -180 to 180
  movss     xmm2, [Half]                                        ; load 180
  comiss    xmm0, [Quarter]                                     ; compare with 90
  ja        .Sine_Mirror                                        ; branch if it is more
  xorps     xmm3, xmm3                                          ; load 0
  subss     xmm3, xmm2                                          ; it is -180 now
  movaps    xmm2, xmm3                                          ; the mirror for the other end
  addss     xmm3, [Quarter]                                     ; it is -90 now
  comiss    xmm0, xmm3                                          ; compare with -90
  jae       .Sine_Series                                        ; branch if it is not less
.Sine_Mirror:
  subss     xmm2, xmm0                                          ; 180 or -180, minus the angle
  movaps    xmm0, xmm2                                          ; this one has the same sine
.Sine_Series:
  mulss     xmm0, [To_Radians]                                  ; from degrees to radians
  movaps    xmm2, xmm0                                          ; copy it
  mulss     xmm2, xmm2                                          ; its square
  movss     xmm1, [Series]                                      ; begin with the smallest number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+4]                                    ; plus the next number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+8]                                    ; plus the next number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+12]                                   ; plus the next number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+16]                                   ; plus the last number
  mulss     xmm0, xmm1                                          ; times the angle
  ret                                                           ; return to caller

;
; @brief   Finds the angle of a direction.
;
; @details It is wrong by a quarter of a degree at most.
;
; @param   xmm0  X of the direction
; @param   xmm1  Y of the direction
; @retval  xmm0  angle from 0 to 360 degrees
;
Angle_Of:
.Angle_Of_Start:
  movaps    xmm2, xmm0                                          ; copy X
  andps     xmm2, [No_Sign]                                     ; without its sign
  movaps    xmm3, xmm1                                          ; copy Y
  andps     xmm3, [No_Sign]                                     ; without its sign
  movaps    xmm4, xmm2                                          ; copy X
  maxss     xmm4, xmm3                                          ; the longer one
  xorps     xmm5, xmm5                                          ; load 0
  comiss    xmm4, xmm5                                          ; is there a direction at all?
  je        .Angle_Of_None                                      ; branch if both are 0
  movaps    xmm5, xmm2                                          ; copy X
  minss     xmm5, xmm3                                          ; the shorter one
  divss     xmm5, xmm4                                          ; shorter by longer: 0 to 1
  movaps    xmm4, xmm5                                          ; copy the slope
  mulss     xmm4, [Slope_2]                                     ; the part that bends the curve
  subss     xmm4, [Slope_1]                                     ; minus the straight part
  mulss     xmm5, xmm4                                          ; the angle, but below zero
  xorps     xmm4, xmm4                                          ; load 0
  subss     xmm4, xmm5                                          ; now from 0 to 45
  movaps    xmm5, xmm4                                          ; back into its place
  comiss    xmm3, xmm2                                          ; is Y the longer one?
  jbe       .Angle_Of_West                                      ; branch if not
  movss     xmm4, [Quarter]                                     ; load 90
  subss     xmm4, xmm5                                          ; count from the other side
  movaps    xmm5, xmm4                                          ; 45 to 90
.Angle_Of_West:
  xorps     xmm4, xmm4                                          ; load 0
  comiss    xmm0, xmm4                                          ; does it go to the west?
  jae       .Angle_Of_South                                     ; branch if not
  movss     xmm2, [Half]                                        ; load 180
  subss     xmm2, xmm5                                          ; the mirror picture
  movaps    xmm5, xmm2                                          ; 90 to 180
.Angle_Of_South:
  comiss    xmm1, xmm4                                          ; does it go to the south?
  jae       .Angle_Of_Done                                      ; branch if not
  movss     xmm2, [Turn]                                        ; load 360
  subss     xmm2, xmm5                                          ; the lower half of the circle
  movaps    xmm5, xmm2                                          ; 180 to 360
.Angle_Of_Done:
  movaps    xmm0, xmm5                                          ; load the result
  ret                                                           ; return to caller
.Angle_Of_None:
  xorps     xmm0, xmm0                                          ; no direction, so 0
  ret                                                           ; return to caller
```

The program that draws the circle:

**`WEEK073/circle.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern Cosine                                                   ; calculates the cosine of an angle
extern DrawRectangle                                            ; draws a filled box
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Circle", 0                                         ; title of the window
Middle_X:
  dd        320.0                                               ; middle of the window
Middle_Y:
  dd        200.0                                               ; middle of the window
Radius:
  dd        150.0                                               ; pixels from the middle
Small_Step:
  dd        5.0                                                 ; degrees between two points

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Angle:
  resd      1                                                   ; angle of this point

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks around the middle, five degrees at a time.
;
; @details Cosine says how far across, sine how far up.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       dword [Angle], 0                                    ; begin in the east
  mov       r13d, 72                                            ; 72 points
.main_Point:
  movss     xmm0, [Angle]                                       ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Radius]                                      ; as far as the radius
  addss     xmm0, [Middle_X]                                    ; from the middle
  cvtss2si  ebx, xmm0                                           ; X as a whole number
  movss     xmm0, [Angle]                                       ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Radius]                                      ; as far as the radius
  movss     xmm1, [Middle_Y]                                    ; load the middle
  subss     xmm1, xmm0                                          ; the screen counts down
  cvtss2si  r12d, xmm1                                          ; Y as a whole number
  mov       ecx, ebx                                            ; load X
  mov       edx, r12d                                           ; load Y
  mov       r8d, 4                                              ; load the width
  mov       r9d, 4                                              ; load the height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the point
  movss     xmm0, [Angle]                                       ; load the angle
  addss     xmm0, [Small_Step]                                  ; a little further
  movss     [Angle], xmm0                                       ; store it
  dec       r13d                                                ; one point less to do
  jnz       .main_Point                                         ; repeat for all
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Let the circle have only 6 points. Which number do you change for that, and to what? Which shape do you see?
> 2. Multiply only the cosine by 2. What becomes of the circle?
> 3. Which angle does `Angle_Of` give for (0, 0)? Is there a right answer?

---

## Part 4: Common mistakes

- **Degrees and radians are mixed up.** The result is a number between −1 and 1, so it looks fine, but it is nonsense. Our functions want degrees. The ones from the C library want radians.
- **Sine and cosine are swapped.** Then the player walks to the north when they look to the east. Remember: **co**sine is east, X.
- **The screen is upside down.** Y grows downward there. Subtract the sine.
- **A register is lost.** `Sine` changes `xmm0` to `xmm3` and `eax`. Keep the angle in memory if you need it twice.
- **The test for (0, 0) is missing.** Then the function divides 0 by 0. The result is *not a number*, and it infects everything that you calculate with it.

See every line of the programs of this chapter at work in [WEEK073a.md](WEEK073a.md).

---

## Part 5: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Which way?

Fill in the direction, or the angle from 0 to 360.

| ****Angle**** | ****Direction**** | ****Cosine**** | ****Sine**** |
| ------------- | ----------------- | -------------- | ------------ |
| 90            |                   |                |              |
| 180           |                   |                |              |
| 270           |                   |                |              |
| 360           |                   |                |              |
| −90           |                   |                |              |
| 450           |                   |                |              |

### 2. Without a computer

The sine of 30 degrees is 0.5. Which other angles between 0 and 360 have the sine 0.5 or −0.5? Use the circle. There are three more.

### 3. Fill the gaps

These lines find the X of a point on the circle.

`movss` `xmm0, [`\_\_\_\_\_\_\_\_`]`

`call` \_\_\_\_\_\_\_\_

`mulss` `xmm0, [`\_\_\_\_\_\_\_\_`]`

`addss` `xmm0, [`\_\_\_\_\_\_\_\_`]`

### 4. A wave

Write `wave.asm`. For every second X from 0 to 638 it puts a point at the height of the sine of X. How many waves fit into the window, if one pixel is one degree?

### 5. Be the repair shop

`broken.asm` should draw the same calm wave as `wave.asm`. Instead you see this:

![broken](broken.png)

*That is not one wave. Or is it?*

Somebody read in a book about C that `sin` needs radians… What went wrong?

### 6. A spiral

Make `spiral.asm` out of the circle: after each point the radius grows by 0.6. How many points do you need for four turns?

![spiral](spiral.png)

*One more `addss` makes a snail out of a circle.*

### 7. The hand of a clock

Write `hand.asm`: a line of 150 pixels from the middle that turns once in 60 seconds, like the hand of a clock. It begins at the top. How many degrees is that in one second? And in which direction does the angle change?

### 8. Find the angle

Try to say the angle for each of these ways before you calculate it: (10, 0), (10, 10), (0, 5), (−7, 0), (−3, −3), (4, −8). Then write `radar.asm`, and let `Angle_Of` answer.

### 9. For the game

Write a program with a green square in the middle of the window: the player. The arrow keys to the left and right turn it, the arrow key up lets it walk in the direction in which it looks. A short line shows this direction. You need `Sine`, `Cosine`, `Step` and `IsKeyDown`. This is exactly how the player of the 3D engine will walk. (A solution is `walker.asm`.)

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 6: Review

1. In which direction is 0 degrees, and in which one 90?
2. What does the cosine say about one step?
3. Why is the sine of a small angle nearly the angle itself?
4. What must be done with a large angle before the series?
5. How do you get the cosine from the sine?
6. Why does `Angle_Of` only need to calculate angles from 0 to 45?
7. *Chapter 30:* What is 1 × 2 × 3 × 4 × 5 called?
8. *Chapter 43:* Which bit does `No_Sign` remove?
9. *Chapter 24:* What does `ret` do with the top of the stack?

---

## Part 7: The Programs of This Week

All programs of this chapter lie in the folder `WEEK073`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK073
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: this should be two calm waves. |
| [circle.asm](circle.asm) | Draws a circle out of 72 points. |
| [fixed.asm](fixed.asm) | Solution: Sine wants degrees, and X is a number of degrees already. *(solution of an exercise)* |
| [hand.asm](hand.asm) | Solution: the hand of a clock turns once in a minute. *(solution of an exercise)* |
| [radar.asm](radar.asm) | Solution: finds the angle from a guard to the player. *(solution of an exercise)* |
| [spiral.asm](spiral.asm) | Solution: the radius grows with the angle. *(solution of an exercise)* |
| [table.asm](table.asm) | Shows sine and cosine of some angles. |
| [walker.asm](walker.asm) | Solution: a player that turns and walks. *(solution of an exercise)* |
| [wave.asm](wave.asm) | Solution: draws the sine as a line. |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK073a.md](WEEK073a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [51-angles.pdf](../textbook/steps/51-angles.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A short formula is exact enough for a game.
2. Bring the angle into a small range first.
3. `atan2` turns two distances into an angle.
4. Use it to let an enemy look at the player.

---

## Glossary

|               |                                                              |
| ------------- | ------------------------------------------------------------ |
| **angle**     | How far something is turned.                                 |
| **degree**    | One of 360 equal parts of a full turn.                       |
| **radian**    | An angle, measured by the way along the edge of a circle with radius 1. |
| **cosine**    | How far to the east one step takes you.                      |
| **sine**      | How far to the north one step takes you.                     |
| **series**    | A sum whose parts get smaller and smaller.                   |
| **tail call** | A `jmp` to another function in place of `call` and `ret`.    |

---

## Additional Resources

- [Slides of this week](WEEK073-SLIDES.pdf)
- [Every step in GDB](WEEK073a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/51-angles.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 72](../WEEK072/WEEK072.md) | [All weeks](../README.md#syllabus) | [Week 74](../WEEK074/WEEK074.md)
