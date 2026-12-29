# Week 75: Projection: Why Far Things Are Small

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

By the end of this week and the next one, you will be able to:

- Explain why far things look small, with one division
- Turn a place on the map into a point on the screen
- Draw a cube and walk around it
- Say what the graphics card gets from you

This week belongs to **Chapter 53: How 3D becomes a flat picture** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 74

Last week was about *Vectors: Length, Dot Product and Cross Product*. You should be able to explain these sentences in your own words:

- A vector is a way, not a place
- goal minus start gives the way
- The length comes from Pythagoras
- The dot product says how much two arrows agree
- The sign of the cross product says left or right

---

A screen is flat. It has pixels to the right and pixels downward, and that is all. There is no “into the screen”. So how can you look into a deep room there? The answer is a trick that painters found 600 years ago. It needs one single division.

---

## Part 1: Far things are small

Hold your thumb in front of one eye. It is as large as a house on the other side of the street. Is the thumb as large as a house? Of course not. **It is near, and the house is far.**

Now imagine that you look through a window, and you paint on the glass exactly what you see. Light goes in a straight line from the house to your eye. Where it goes through the glass, there you paint the point:

![Figure](img/WEEK075-FIG01.svg)

*Both posts are equally high. On the glass, the far one is smaller.*

Look at the two triangles with their tip at the eye. They have the same form, only the size is different. So this is true:

> height on the glass = height of the post · distance of the glass / distance of the post

**If something is twice as far away, it is half as large.** That is the whole secret. It is called projection, and this chapter could end here. The rest is order.

---

## Part 2: Three questions for each place

For every corner of a wall we ask three questions, seen **from the eye**:

1. How far is it to the **right**?
2. How far is it to the **top**?
3. How far is it to the **front**? This is called the depth.

If you know these three numbers, the point on the screen is easy: divide the first two by the depth. Then multiply by the distance of the glass, measured in pixels. We take 320, half the width of the window. So a thing that lies as far to the right as to the front lands exactly on the right edge. We see 45 degrees to each side, 90 degrees together.

And last, the middle of the window is not at (0, 0) but at (320, 200). And Y grows downward:

**`engine/view.asm`**

```nasm
.To_Screen_Start:
  movss     xmm3, [Half_Width]                                  ; load the zoom
  divss     xmm3, xmm2                                          ; far things get small
  mulss     xmm0, xmm3                                          ; way to the right in pixels
  mulss     xmm1, xmm3                                          ; way to the top in pixels
  addss     xmm0, [Half_Width]                                  ; count from the left edge
  movss     xmm4, [Half_Height]                                 ; load the middle
  subss     xmm4, xmm1                                          ; the screen counts down
  movaps    xmm1, xmm4                                          ; load the second result
  ret                                                           ; return to caller
```

Let us push a point away. It is always 50 units to the right and 50 units up:

**`WEEK075/points.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen
extern To_Screen                                                ; finds the point on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "depth %5.0f   x %6.1f   y %6.1f", 10, 0            ; one line
To_The_Right:
  dd        50.0                                                ; units to the right
Up:
  dd        50.0                                                ; units to the top
Depths:
  dd        50.0, 100.0, 200.0                                  ; units to the front
  dd        400.0, 800.0, 100000.0                              ; and much farther
Depths_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Found_X:
  resd      1                                                   ; X on the screen
Found_Y:
  resd      1                                                   ; Y on the screen

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves one point farther and farther away.
;
; @details It comes nearer to the middle, 320 and 200.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Depths]                                       ; begin with the first depth
.main_Next:
  movss     xmm0, [To_The_Right]                                ; load the way to the right
  movss     xmm1, [Up]                                          ; load the way to the top
  movss     xmm2, [rbx]                                         ; load the way to the front
  call      To_Screen                                           ; where is it on the screen?
  movss     [Found_X], xmm0                                     ; keep X
  movss     [Found_Y], xmm1                                     ; keep Y
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [Found_X]                                     ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [Found_Y]                                     ; printf wants 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  call      printf                                              ; show the line
  add       rbx, 4                                              ; go to the next depth
  lea       rax, [Depths_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 points
Built: points.exe
PS> .\points.exe
depth    50   x  640.0   y -120.0
depth   100   x  480.0   y   40.0
depth   200   x  400.0   y  120.0
depth   400   x  360.0   y  160.0
depth   800   x  340.0   y  180.0
depth 100000   x  320.2   y  199.8
```

At depth 50 it lies on the right edge of the window, and it is so high that it isn’t in the picture any more. With each doubling of the depth, the way to the middle becomes half as long: 320, 160, 80, 40, 20. Very far away, **everything** comes together in the middle. This place is the vanishing point. You have seen it: the two rails of a railway seem to meet there.

---

## Part 3: The three arrows of the eye

How do we get the three numbers? On the map we only know X, Y and the height. And the eye may look in any direction.

Here comes the sentence from the last chapter: **the dot product with a unit vector says how far an arrow goes in its direction.** So we need three unit vectors. They stand square on each other and are fixed to your head:

![Figure](img/WEEK075-FIG02.svg)

*`To_Front`, `To_Right` and `To_Top`. If the head turns, they turn with it.*

- **Front:** without a tilt, that is (cosine, sine, 0) of the angle. You know it from chapter 51.
- **Right:** a quarter turn with the clock. That is (sine, −cosine, 0). Check it: if you look to the east (1, 0), your right hand points to the south (0, −1).
- **Top:** straight up, (0, 0, 1).

If you look up a little, the front arrow goes up, and the top arrow leans back. How much? The tilt is an angle, too, so sine and cosine of the tilt say it. `Set_Arrows` does this. Read it with the picture beside you:

**`engine/view.asm`**

```nasm
.Set_Arrows_Right:
  movss     xmm2, [Turn_Sine]                                   ; load the sine of the angle
  movss     xmm3, [Turn_Cosine]                                 ; load the cosine of the angle
  movss     [To_Right], xmm2                                    ; X to the right
  movaps    xmm0, xmm3                                          ; copy the cosine
  xorps     xmm0, [Flip_Sign]                                   ; turn its sign
  movss     [To_Right+4], xmm0                                  ; Y to the right
  mov       dword [To_Right+8], 0                               ; the head never leans
.Set_Arrows_Front:
  movaps    xmm0, xmm3                                          ; copy the cosine
  mulss     xmm0, [Tilt_Cosine]                                 ; shorter if the eye looks up
  movss     [To_Front], xmm0                                    ; X to the front
  movaps    xmm0, xmm2                                          ; copy the sine
  mulss     xmm0, [Tilt_Cosine]                                 ; shorter if the eye looks up
  movss     [To_Front+4], xmm0                                  ; Y to the front
  movss     xmm4, [Tilt_Sine]                                   ; load the sine of the tilt
  movss     [To_Front+8], xmm4                                  ; height to the front
.Set_Arrows_Top:
  xorps     xmm4, [Flip_Sign]                                   ; turn the sign
  mulss     xmm3, xmm4                                          ; the head goes back
  movss     [To_Top], xmm3                                      ; X to the top
  mulss     xmm2, xmm4                                          ; the head goes back
  movss     [To_Top+4], xmm2                                    ; Y to the top
  movss     xmm0, [Tilt_Cosine]                                 ; load the cosine of the tilt
  movss     [To_Top+8], xmm0                                    ; height to the top
  ret                                                           ; return to caller
```

Sine and cosine cost time, and a map has thousands of corners. But the head turns only once per picture. So `Set_View` calculates the arrows **once**, and all corners use them. This is a very important idea: **what doesn’t change in a loop belongs in front of the loop.**

Now `To_Eye`. First the way from the eye to the place: goal minus start. Then three dot products, now with three numbers each:

**`engine/view.asm`**

```nasm
.To_Eye_Way:
  subss     xmm0, [Eye]                                         ; way from the eye, X
  subss     xmm1, [Eye+4]                                       ; way from the eye, Y
  subss     xmm2, [Eye+8]                                       ; way from the eye, height
.To_Eye_Front:
  movss     xmm3, [To_Front]                                    ; X of the arrow
  mulss     xmm3, xmm0                                          ; times X
  movss     xmm4, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm4, xmm1                                          ; times Y
  addss     xmm3, xmm4                                          ; add both
  movss     xmm4, [To_Front+8]                                  ; height of the arrow
  mulss     xmm4, xmm2                                          ; times the height
  addss     xmm3, xmm4                                          ; how far to the front
.To_Eye_Top:
```

> **Stop and predict**
>
> The eye stands at (0, 0, 0) and looks to the north, so its angle is 90. A lamp hangs at (0, 100, 50). What are the three numbers? Where is the lamp on the screen?

It is 0 to the right, 50 to the top and 100 to the front. 50 × 320 / 100 = 160. So it is at X = 320 and Y = 200 − 160 = 40, in the middle and near the upper edge.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK075`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK075
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: the cube flies out of the window. |
| [cube.asm](cube.asm) | A cube, seen from an eye that walks around it. |
| [fixed.asm](fixed.asm) | Solution: new arrows for each picture. *(solution of an exercise)* |
| [floor.asm](floor.asm) | Solution: a floor made of lines. *(solution of an exercise)* |
| [fly.asm](fly.asm) | Solution: flies over the floor and around the cube. *(solution of an exercise)* |
| [house.asm](house.asm) | Solution: a house made of 10 corners and 17 edges. |
| [points.asm](points.asm) | Shows how far things get small on the screen. |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK075a.md](WEEK075a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [53-projection.pdf](../textbook/steps/53-projection.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Divide by the distance, and far things get small.
2. The eye has three arrows: right, up and forward.
3. Three dot products move a place into the view of the eye.
4. The screen is a window into the world.

---

## Additional Resources

- [Slides of this week](WEEK075-SLIDES.pdf)
- [Every step in GDB](WEEK075a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/53-projection.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 74](../WEEK074/WEEK074.md) | [All weeks](../README.md#syllabus) | [Week 76](../WEEK076/WEEK076.md)
