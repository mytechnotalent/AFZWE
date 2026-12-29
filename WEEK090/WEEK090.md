# Week 90: Things: Flat Pictures That Always Face You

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

- Explain why a flat picture always faces you
- Describe all kinds of things in one table
- Choose one of eight pictures from two angles
- Add things to a world while it runs

This week belongs to **Chapter 63: Things: pictures that face you** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 89

Last week was about *Doors and Lifts: The Hand and Things That Move*. You should be able to explain these sentences in your own words:

- Use looks for the nearest line in front of you
- A door has states: closed, opening, open, closing
- The number of the action comes from the editor
- The engine only moves the height of a sector

---

Your world is well built, but empty. In this chapter come lamps, barrels, medikits and enemies. They stand still for now. And none of them is a body with a front and a back: all are flat pictures. This trick is called a billboard, and it filled a whole decade of games.

---

## Part 1: Turn to me!

Imagine a cutout figure made of cardboard. From the front it looks good. From the side it is a thin line. But what if somebody turned it all the time, so that it always faces you? You would never see that it is flat.

So we need two edges, a left one and a right one. You already have the arrow that points to the right of your view: `To_Right` from chapter 53. From the place of the thing go some units along this arrow, and some units against it:

![Figure](img/WEEK090-FIG01.svg)

*Seen from above. The picture stands across your view.*

**`engine/thing.asm`**

```nasm
.Side_Step_Start:
  movss     xmm1, [To_Right+4]                                  ; load the arrow to the right, Y
  mulss     xmm1, xmm0                                          ; so far
  addss     xmm1, [rcx+Body.y]                                  ; from the thing
  mulss     xmm0, [To_Right]                                    ; the same for X
  addss     xmm0, [rcx+Body.x]                                  ; from the thing
  ret                                                           ; return to caller
```

The clear points of the picture are thrown away by the shader (`discard`). Else every enemy would stand in a black box.

---

## Part 2: A table of all kinds

What is the difference between a barrel and a demon? For the engine: **only some numbers**. One line of the table, one kind:

**`engine/thing.asm`**

```nasm
Kinds:
  dd        3004, 'POSS', SOLID | ENEMY                         ; soldier
  dd        20.0, 56.0, 20, 800.0, 9, 75.0                      ; size, health and fight
  dd        0, 11, 7                                            ; gift, amount and pictures
```

| **Field**                  | **Meaning, and the value for the soldier**                   |
| -------------------------- | ------------------------------------------------------------ |
| `type`                     | the number in the editor: 3004                               |
| `name`                     | how its pictures begin: `POSS`                               |
| `flags`                    | it is solid, and it is an enemy                              |
| `radius`, `height`         | 20 and 56 units                                              |
| `health`                   | 20 points                                                    |
| `reach`, `damage`, `speed` | it shoots up to 800 units far, takes up to 9 points, walks 75 units per second |
| `gift`, `amount`, `frames` | for items: what they give. For enemies: the last picture and the first one of the fall |

This is data-driven programming. Do you want a new kind of barrel? Add three lines, not a function. The numbers and names are those of Doom, so the editor knows all of them.

`Things` is the second table: all things that exist **right now**. An entry with the kind 0 is free. `Load_Things` goes through the places of the map and calls `Add_Thing` for each. Later in the game, `Add_Thing` also makes blood and dust.

---

## Part 3: The Programs of This Week

All programs of this chapter lie in the folder `WEEK090`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK090
```

| Program | What it does |
| --- | --- |
| [barrels.asm](barrels.asm) | Solution: a circle of barrels around the player. *(solution of an exercise)* |
| [broken.asm](broken.asm) | A program with a mistake: the map is empty. |
| [fixed.asm](fixed.asm) | Solution: first comes the map, then come its things. *(solution of an exercise)* |
| [magnet.asm](magnet.asm) | Solution: the player pulls all items near. *(solution of an exercise)* |
| [smoke.asm](smoke.asm) | Solution: smoke rises in front of the player. *(solution of an exercise)* |
| [things.asm](things.asm) | All things stand in their places. |
| [turn.asm](turn.asm) | Solution: an imp turns and shows its eight sides. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 barrels
PS> .\barrels.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK090a.md](WEEK090a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [63-things.pdf](../textbook/steps/63-things.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A sprite is a flat picture that turns to the eye.
2. The right arrow of the eye gives its left and right edge.
3. One table describes all kinds of things.
4. A new kind is a new row.

---

## Additional Resources

- [Slides of this week](WEEK090-SLIDES.pdf)
- [Every step in GDB](WEEK090a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/63-things.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 89](../WEEK089/WEEK089.md) | [All weeks](../README.md#syllabus) | [Week 91](../WEEK091/WEEK091.md)
