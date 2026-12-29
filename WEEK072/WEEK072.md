# Week 72: Angles, Sine and Cosine: One Number for Every Direction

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

- Say every direction with one number
- Explain sine and cosine with a circle
- Calculate a sine with nothing but plus and times
- Find the angle from an enemy to the player

This week belongs to **Chapter 51: Angles, sine and cosine from zero** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 71

Last week was about *The 3D Engine: The Plan, Many Files and the First Window*. You should be able to explain these sentences in your own words:

- An engine knows no story, no map and no monster by name
- global offers a name, `extern` asks for one
- One file for one job
- A script never forgets a step
- Begin with the part that shows something

---

The player turns to the left and walks. In which direction? In the 2D game there were only four, and that was easy. In 3D there are endlessly many. This chapter gives you two small functions that solve it. They have strange names, and in school they come late. But the idea is simple, and you need only a circle.

---

## Part 1: Angles

An angle says how far something is turned. We measure it in degrees. A full turn has 360 of them. Why 360? People in Babylon counted this way thousands of years ago, and the number is handy: you can divide it by 2, 3, 4, 5, 6, 8, 9, 10 and 12.

In our engine 0 degrees is **east**, to the right on the map. Then we count **against** the clock:

![Figure](img/WEEK072-FIG01.svg)

*The map of all directions. North is up, as on every map.*

Ultimate Doom Builder counts in the same way. So if a thing in the editor looks to 90, it looks to the north in our engine, too. And what about 450 degrees? That is one full turn and 90 more. **It is the same direction as 90.** And −90 is the same as 270.

---

## Part 2: Two answers from a circle

Now the question that every game must answer. The player stands in the middle of a circle and looks to 30 degrees. They walk 1 unit. **How far to the east and how far to the north did they get?**

Imagine a circle with the radius 1. You walk from the middle to its edge:

![Figure](img/WEEK072-FIG02.svg)

*One step to 30 degrees is 0.866 steps to the east and 0.5 steps to the north.*

That is all. These two numbers have names:

- The cosine of an angle says **how far to the east** you get with one step.
- The sine of an angle says **how far to the north** you get with one step.

If you walk 100 units and not 1, multiply both by 100. Here is a table from our own program. Check it with the circle and a finger:

**`WEEK072/table.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Cosine                                                   ; calculates the cosine of an angle
extern printf                                                   ; writes text on the screen
extern Sine                                                     ; calculates the sine of an angle

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%5.0f %8.4f %8.4f", 10, 0                          ; angle, sine and cosine
Angles:
  dd        0.0, 30.0, 45.0, 60.0, 90.0                         ; degrees up to a quarter turn
  dd        135.0, 180.0, 270.0, 360.0                          ; and the rest of the circle
Angles_End:

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Now:
  resd      1                                                   ; angle of this line
Up:
  resd      1                                                   ; its sine
Across:
  resd      1                                                   ; its cosine

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Prints a table of sine and cosine.
;
; @details The functions are our own.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Angles]                                       ; begin with the first angle
.main_Next:
  mov       eax, [rbx]                                          ; load the angle
  mov       [Now], eax                                          ; keep it
  movss     xmm0, [rbx]                                         ; load the angle
  call      Sine                                                ; its sine
  movss     [Up], xmm0                                          ; keep it
  movss     xmm0, [rbx]                                         ; load the angle
  call      Cosine                                              ; its cosine
  movss     [Across], xmm0                                      ; keep it
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [Now]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [Up]                                          ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [Across]                                      ; printf wants 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  call      printf                                              ; show the line
  add       rbx, 4                                              ; go to the next angle
  lea       rax, [Angles_End]                                   ; load address behind the last one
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
PS> ..\engine\build.ps1 table
Built: table.exe
PS> .\table.exe
    0   0.0000   1.0000
   30   0.5000   0.8660
   45   0.7071   0.7071
   60   0.8660   0.5000
   90   1.0000   0.0000
  135   0.7071  -0.7071
  180   0.0000  -1.0000
  270  -1.0000   0.0000
  360   0.0000   1.0000
```

At 0 degrees you go only to the east, so the cosine is 1 and the sine is 0. At 90 degrees it is the other way around. At 180 degrees you go to the west, and that is −1. At 45 degrees both are equal.

> **Stop and predict**
>
> Why are both 0.7071 at 45 degrees, and not 0.5? Think of a square with this diagonal. What does the rule of Pythagoras say?

The way is 1 long. So by Pythagoras, east × east + north × north = 1. And 0.7071 × 0.7071 is 0.5, twice that is 1. It fits. **This is true for every angle**, and it is a good test for your function.

---

## Part 3: Draw it

If you go through all angles and put a point at each place, you must get a circle. A program with only 72 points shows it:

**`WEEK072/circle.asm`**

```nasm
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
```

![circle](circle.png)

![wave](wave.png)

*On the left: cosine to the side, sine to the top, for 72 angles. On the right: only the sine, and the angle grows to the right.*

One line is different from the map: `subss`. On a map north is up and gets **larger**. On the screen Y gets larger **downward**. So we take the sine away from the middle.

On the right you see why people speak of a wave. The sine goes up and down again and again, for ever. Sound, water, and light have this form. So this function isn’t only good for games.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK072`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK072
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

Go to [WEEK072a.md](WEEK072a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [51-angles.pdf](../textbook/steps/51-angles.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. An angle is one number for a direction.
2. Cosine is the way to the side, sine is the way up.
3. Both stay between minus 1 and 1.
4. 360 degrees are the same as 2 times pi.

---

## Additional Resources

- [Slides of this week](WEEK072-SLIDES.pdf)
- [Every step in GDB](WEEK072a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/51-angles.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 71](../WEEK071/WEEK071.md) | [All weeks](../README.md#syllabus) | [Week 73](../WEEK073/WEEK073.md)
