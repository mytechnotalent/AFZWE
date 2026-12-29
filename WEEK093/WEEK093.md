# Week 93: An Enemy That Thinks: Seven States, Eyes and Ears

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

- Build a mind out of states
- Let somebody see, hear and forget
- Give the player a fair chance
- Explain why simple rules look clever

This week belongs to **Chapter 65: An enemy that thinks** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 92

Last week was about *A Weapon: Aiming with Two Products*. You should be able to explain these sentences in your own words:

- The dot product says how far away the target is
- The cross product says how far beside the line it stands
- A wall in between protects the target
- A weapon has a clock
- The weapon is drawn last, flat on the glass

---

In chapter 52 you wrote a hunter: a point that always came nearer. Now it gets a body, eyes, ears and a weapon. You will be surprised how little is needed to make somebody look alive.

---

## Part 1: Seven states

An enemy is always in exactly one state. Each state has its picture, its time and its rules for what comes next:

![Figure](img/WEEK093-FIG01.svg)

*The whole mind of an enemy. A hit leads to HURTS from every state of the living.*

`Step_Enemy` looks at the state and calls the function for it, once in each picture. No function waits for anything. Each one does only a tiny step and goes home at once. So all enemies, all doors and you move **at the same time**, on a single thread.

---

## Part 2: Waiting: eyes and ears

An enemy that waits asks two questions in every picture.

**Do I see you?** It sees only what is in front of it, half a circle. For this it calculates the angle to you, minus the angle in which it looks. If the cosine of the difference is above 0, you are in front. Then comes the ray: is there a wall between you?

**`engine/enemy.asm`**

```nasm
  call      Look_At_Player                                      ; where is the player?
  movss     xmm0, [Way_Angle]                                   ; load the direction
  subss     xmm0, [rbx+Body.angle]                              ; compare with where it looks
  call      Cosine                                              ; above 0 is in front
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is it in front?
  jbe       .Sees_Front_No                                      ; branch if it is behind
  mov       rcx, rbx                                            ; load the enemy
  call      Can_See                                             ; is a wall between them?
```

So you can sneak up on a soldier from behind. Try it!

**Do I hear a shot?** `Noise` is 1 in the picture in which you shoot. Then **everybody** comes. It is simple, but it teaches the player to think before shooting.

> **Stop and predict**
>
> A soldier looks to the west and stands to the east of you. Its back is turned to the wall, there is nothing between you. Does it see you? And what about one that looks to the north?

The first one looks straight at you: the difference is 0 degrees, and the cosine is 1. For the second one the difference is 90 degrees, the cosine is 0, and that isn’t above 0. It doesn’t see you, just so.

---

## Part 3: The Programs of This Week

All programs of this chapter lie in the folder `WEEK093`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK093
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: nobody falls. |
| [crowd.asm](crowd.asm) | Solution: six more demons wait in the hall. *(solution of an exercise)* |
| [fight.asm](fight.asm) | The enemies wake up, and they fight. |
| [fixed.asm](fixed.asm) | Solution: Step_Enemies must run in every picture. *(solution of an exercise)* |
| [immortal.asm](immortal.asm) | Solution: the player can't be hurt. *(solution of an exercise)* |
| [slow.asm](slow.asm) | Solution: the key F makes the enemies slow. *(solution of an exercise)* |
| [states.asm](states.asm) | Solution: writes down what an enemy does. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK093a.md](WEEK093a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [65-enemy.pdf](../textbook/steps/65-enemy.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A mind can be a number: the state.
2. Every state has a time and a next state.
3. Seeing needs a direction and a `free` line.
4. Hearing needs only a distance.

---

## Additional Resources

- [Slides of this week](WEEK093-SLIDES.pdf)
- [Every step in GDB](WEEK093a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/65-enemy.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 92](../WEEK092/WEEK092.md) | [All weeks](../README.md#syllabus) | [Week 94](../WEEK094/WEEK094.md)
