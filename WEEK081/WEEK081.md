# Week 81: Walls: Corners, Triangles and Laying a Texture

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

- Say what the graphics card wants to know about a corner
- Lay a picture on a wall, once or a hundred times
- Cut a line of the map into its three pieces
- Open a door by changing one single number

This week belongs to **Chapter 57: Walls** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 80

Last week was about *Colors, Patches and Textures: Pictures from 1993*. You should be able to explain these sentences in your own words:

- A pixel is a number in a palette
- A picture is stored in columns
- Posts `leave` out what is transparent
- A wall texture is put together from patches
- The card gets red, green, blue and alpha

---

You have a map as a frame, and you have pictures. Now they come together. At the end of this chapter you will stand in a hall with real walls. And you will understand why a step, a window and a door are the same thing.

---

## Part 1: What the card wants to know

The graphics card draws shapes with three or four corners. For each corner it wants five numbers:

**`engine/engine.inc`**

```nasm
struc Corner                                                    ; one corner of a shape, 20 bytes
.x:
  resd      1                                                   ; place from west to east
.y:
  resd      1                                                   ; place from south to north
.z:
  resd      1                                                   ; height
.u:
  resd      1                                                   ; place in the picture, across
.v:
  resd      1                                                   ; place in the picture, down
endstruc
```

`x`, `y` and `z` say where the corner is on the map. The matrix from chapter 53 does the rest. But what are `u` and `v`?

They say **which point of the picture** belongs to this corner. They don’t count in pixels but in whole pictures: 0 is the left edge, 1 is the right edge. For `v`, 0 is the top and 1 is the bottom:

![Figure](img/WEEK081-FIG01.svg)

*Every corner of the wall gets a corner of the picture. The card stretches everything between them.*

Here is a wall that is nothing but data, four corners with five floats each:

**`WEEK081/one.asm`**

```nasm
My_Wall:
  dd        -100.0, 150.0, 0.0, 0.0, 1.0                        ; corner 0, at the bottom left
  dd        -100.0, 150.0, 128.0, 0.0, 0.0                      ; corner 1, at the top left
  dd        150.0, 150.0, 128.0, 1.0, 0.0                       ; corner 2, at the top right
  dd        150.0, 150.0, 0.0, 1.0, 1.0                         ; corner 3, at the bottom right
Start_Eye:
```

`Draw_Shape` sends them to the card. First it says which picture, then how bright, then the corners:

**`engine/wall.asm`**

```nasm
  call      rlSetTexture                                        ; use this picture
  mov       ecx, 7                                              ; pieces with four corners
  call      rlBegin                                             ; begin
  mov       ecx, r13d                                           ; red
  mov       edx, r13d                                           ; green
  mov       r8d, r13d                                           ; blue
  mov       r9d, 255                                            ; not clear
  call      rlColor4ub                                          ; all corners get this color
```

![one](one.png)

![tiles](tiles.png)

*On the left `u` and `v` go from 0 to 1. On the right they go from 0 to 2.*

> **Stop and predict**
>
> On the right the picture is there four times, and yet there is only one wall. Where in the numbers does this come from? What would you see with `u` from 0 to 0.5?

If a number is larger than 1, the card begins the picture again. So with 0 to 2 it fits twice. **One wall may repeat its picture as often as it likes, and it costs nothing.** With 0 to 0.5 you see only the left half, twice as wide.

---

## Part 2: How long is the wall?

A picture shouldn’t be stretched. A stone must have the same size on a short wall and on a long one. The rule in Doom is simple: **one point of the picture is one unit of the map.**

So a wall with 512 units and a picture with 128 points repeats it 512 / 128 = 4 times. `u` begins at 0 and ends at 4. The length comes from Pythagoras, once more:

**`engine/wall.asm`**

```nasm
  movss     xmm0, [To_X]                                        ; load the right end
  subss     xmm0, [From_X]                                      ; way from the left end, X
  movss     xmm1, [To_Y]                                        ; load the right end
  subss     xmm1, [From_Y]                                      ; way from the left end, Y
  call      Length                                              ; how long is the wall?
  movss     [Wall_Length], xmm0                                 ; keep it
```

And downward? Somewhere the picture must begin. We call this height the hook, like the hook from which a real picture hangs. The row of the picture for a height is hook minus height:

**`engine/wall.asm`**

```nasm
.Set_Corner_Start:
  mov       rax, [rdx]                                          ; load X and Y at once
  mov       [rcx+Corner.x], rax                                 ; store both
  movss     [rcx+Corner.z], xmm4                                ; store the height
  movss     xmm0, [Hook]                                        ; load the start of the picture
  subss     xmm0, xmm4                                          ; how many rows below it?
  cvtsi2ss  xmm1, dword [r8+Picture.height]                     ; load the height of the picture
  divss     xmm0, xmm1                                          ; as a part of the picture
  movss     [rcx+Corner.v], xmm0                                ; store the place down
  cvtsi2ss  xmm1, dword [r8+Picture.width]                      ; load the width of the picture
  divss     xmm5, xmm1                                          ; as a part of the picture
  movss     [rcx+Corner.u], xmm5                                ; store the place across
  ret                                                           ; return to caller
```

---

## Part 3: The Programs of This Week

All programs of this chapter lie in the folder `WEEK081`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK081
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: the picture is upside down. |
| [door.asm](door.asm) | Solution: a door that opens by itself. |
| [fixed.asm](fixed.asm) | Solution: rows of a picture count from the top to the bottom. *(solution of an exercise)* |
| [flicker.asm](flicker.asm) | Solution: a broken lamp in the hall. *(solution of an exercise)* |
| [one.asm](one.asm) | One wall with one picture on it. |
| [poster.asm](poster.asm) | Solution: our own picture on all walls of the hall. *(solution of an exercise)* |
| [tiles.asm](tiles.asm) | Solution: the same picture four times. |
| [walls.asm](walls.asm) | All walls of the map, with their pictures. |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK081a.md](WEEK081a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [57-walls.pdf](../textbook/steps/57-walls.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A wall is two triangles.
2. A corner has a place, a place in the picture and a light.
3. u goes along the wall, v goes down.
4. The length of the wall says how often the picture repeats.

---

## Additional Resources

- [Slides of this week](WEEK081-SLIDES.pdf)
- [Every step in GDB](WEEK081a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/57-walls.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 80](../WEEK080/WEEK080.md) | [All weeks](../README.md#syllabus) | [Week 82](../WEEK082/WEEK082.md)
