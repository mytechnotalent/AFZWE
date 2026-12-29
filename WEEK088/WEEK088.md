# Week 88: Doors and Lifts: The Ray, a Straight Line That Asks Questions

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

- Find what a straight line hits first
- Use the same function for hands, eyes and bullets
- Move doors and lifts with a small state machine
- Run actions that somebody chose in the editor

This week belongs to **Chapter 62: Doors and lifts** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 87

Last week was about *Collision: Walls That Stop You and Stairs That Carry You*. You should be able to explain these sentences in your own words:

- Find the nearest place on the wall, then compare the distance
- Compare squares and save the root
- A step may be only so high, and a gap must be high enough
- Pushing back from the wall makes you slide
- Gravity works in every frame

---

You stand in front of the door and press E. How does the program know that you mean **this** door? It sends out a straight line and looks what it hits. This idea is worth a chapter of its own. With the same line, bullets will fly and enemies will see.

---

## Part 1: The ray

A ray has a start and an arrow. The arrow says how far it goes: X, Y and height, six floats. A place on the ray is start + *t* × arrow. For *t* = 0 you are at the start, for *t* = 1 at the end, and for 0.25 after a quarter of the way.

![Figure](img/WEEK088-FIG01.svg)

*Where the ray meets the wall is only a number.*

Both the ray and the wall are arrows. Where do they cross? Chapter 52 has shown you the cross product. Three of them give the answer: one tells whether both arrows are parallel, and the other two give the part of the wall and the part of the ray. **Both must be between 0 and 1.** Else they would only meet if they were longer.

**`engine/trace.asm`**

```nasm
  movaps    xmm0, xmm3                                          ; copy it
  divss     xmm0, xmm1                                          ; which part of the line is it?
  xorps     xmm3, xmm3                                          ; load 0
  comiss    xmm0, xmm3                                          ; before the start?
  jb        .Cross_Line_None                                    ; branch if it is
  comiss    xmm0, [Full]                                        ; behind the end?
  ja        .Cross_Line_None                                    ; branch if it is
```

> **Stop and predict**
>
> A ray crosses three walls at *t* = 0.7, *t* = 0.2 and *t* = 1.4. Which one is hit? And what if the wall at 0.2 is an open door?

It hits the one at 0.2. The one at 1.4 is too far away. But an open door shouldn’t stop anything. Then it is the one at 0.7. So we need a second question for each line: **does this one count?**

---

## Part 2: A question as a value

For a hand, other lines count than for a bullet. A hand stops at a switch. A bullet flies over it. Should we write `Follow_Ray` twice? No! We give it the **question**, the address of a function:

**`engine/trace.asm`**

```nasm
.Follow_Ray_Next:
  mov       rcx, rbx                                            ; load the line
  call      Cross_Line                                          ; does the ray cross it?
  comiss    xmm0, [Ray_End]                                     ; is it the nearest one so far?
  jae       .Follow_Ray_Skip                                    ; branch if not
  movss     [Here], xmm0                                        ; keep the place
  mov       rcx, rbx                                            ; load the line
  call      r14                                                 ; does this line count?
  test      eax, eax                                            ; is the answer no?
  jz        .Follow_Ray_Skip                                    ; branch if it is
  mov       eax, [Here]                                         ; load the place
  mov       [Ray_End], eax                                      ; the ray ends there
  mov       r13, rbx                                            ; keep the line
.Follow_Ray_Skip:
```

`call r14` calls whatever it was given. Whoever wants to use a ray brings a function with it. You know function pointers from chapter 36. A function that is handed over like this is called a callback.

`Stops_Ray` is the usual question: a line stops the ray if it is a wall, or if the ray hits the step below or the piece above. For this it calculates how high the ray is at this place.

---

## Part 3: The Programs of This Week

All programs of this chapter lie in the folder `WEEK088`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK088
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: the door doesn't open. |
| [doors.asm](doors.asm) | The key E opens doors and calls lifts. |
| [finder.asm](finder.asm) | Solution: measures how far the next wall is. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: Move_Doors must run in every picture. *(solution of an exercise)* |
| [open.asm](open.asm) | Solution: the door opens when you come near. *(solution of an exercise)* |
| [remote.asm](remote.asm) | Solution: a remote control for the door and the lift. *(solution of an exercise)* |
| [warning.asm](warning.asm) | Solution: a warning light while the door moves. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK088a.md](WEEK088a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [62-doors.pdf](../textbook/steps/62-doors.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A ray has a start and a direction.
2. The smallest distance is the first hit.
3. One function serves hands, eyes and bullets.
4. The question itself can be a parameter.

---

## Additional Resources

- [Slides of this week](WEEK088-SLIDES.pdf)
- [Every step in GDB](WEEK088a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/62-doors.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 87](../WEEK087/WEEK087.md) | [All weeks](../README.md#syllabus) | [Week 89](../WEEK089/WEEK089.md)
