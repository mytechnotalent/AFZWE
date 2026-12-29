# Week 97: A Tour of the Real FighterVex: Reading a Large Program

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

- Find your way in 23,000 lines of assembler
- Explain how a large map stays quick
- Say how four computers play in the same world
- Read code that you didn’t write

This week belongs to **Chapter 68: A tour of the real FighterVex** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 96

Last week was about *Sound and Music: Numbers That You Can Hear*. You should be able to explain these sentences in your own words:

- A sound is a list of heights
- The sample rate says how many heights there are in one second
- A tone is a sine
- Things ask for a sound, one place plays it
- Music is read in small pieces while the game goes on

---

This book has a big brother: **FighterVex**, a complete game. It is written in the same language, in the same style and with the same library. It has more than 23,000 lines. You could be afraid of that. But you will see: **you know the building already. It only has more rooms.**

---

## Part 1: Who is FighterVex?

FighterVex is the name of a hacker whom nobody has ever seen. Six years ago FighterVex broke into companies that hid things, and left the doors open behind. Then a night guard of a company called Oblique Systems sends a video: forty guards stand in a corridor and breathe in the same moment. The program that protects the city, WARDEN, steers more than locks and cameras. And the core of WARDEN isn’t connected to anything. Somebody has to go there.

You are that somebody.

---

## Part 2: The same rooms

| **Your engine**         | **FighterVex**                                     | **What is more there**                                       |
| ----------------------- | -------------------------------------------------- | ------------------------------------------------------------ |
| `wad.asm`               | `wad.asm`                                          | up to 32 WADs; a map can bring its own pictures              |
| `map.asm`               | `map.asm`                                          | the same lists                                               |
| `picture.asm`           | `textures.asm`, `looks.asm`                        | PNG and JPG files, animated walls, switches that change      |
| `wall.asm`, `floor.asm` | `mesh.asm`                                         | all surfaces are calculated once and stay on the graphics card |
| `light.asm`             | `view.asm`, `shaders`                              | a sky, smooth edges, a picture with more points than your screen has |
| `solid.asm`             | `body.asm`, `grid.asm`                             | only near lines are tested                                   |
| `trace.asm`             | `trace.asm`, `fight.asm`                           | missiles, explosions, also floors and ceilings               |
| `door.asm`              | `movers.asm`, `keys.asm`                           | keys, lines that work when you step over them                |
| `thing.asm`             | `sprites.asm`, `items.asm`                         | all sprites in one go                                        |
| `weapon.asm`            | `weapons.asm`                                      | nine weapons                                                 |
| `enemy.asm`             | `enemies.asm`, `noise.asm`                         | all enemies of Doom II; noise goes from room to room         |
| `health.asm`            | `health.asm`, `hud.asm`, `exits.asm`, `menu.asm`   | a menu, a full screen, the next map                          |
| `sound.asm`             | `sound.asm`, `music.asm`                           | many voices at once                                          |
|                         | `net.asm`, `events.asm`, `copies.asm`, `mates.asm` | up to four players over a network                            |
|                         | `config.asm`, `options.asm`                        | settings from a text file, and the test button of the editor |

Let us look at the four most interesting ideas.

---

## Part 3: Idea 1: a grid for large maps

`Can_Stand` tests **every** line of the map. With 75 lines nobody notices. With 10,000 lines, 100 enemies and three tries for each step, it would be 3 million tests for each picture.

But only a few lines are near you! So FighterVex puts a grid over the map, like the squares on a city map. When the map is loaded, each square gets a list of the lines that touch it. Later the game calculates your square, one division for X and one for Y, and tests only the lines on that list.

![Figure](img/WEEK097-FIG01.svg)

*The red point asks its square: which lines do you have?*

Your BSP tree does nearly the same: it answers “where am I?” without looking everywhere. The idea behind both has a name, spatial index.

The lists are made in two rounds, and that is elegant: the first round only **counts** how many lines each square gets. Then everybody knows where their list begins, and the second round **fills** them in. All lists lie in one single piece of memory, without gaps.

---

## Part 4: Idea 2: draw everything with a few calls

Your `Draw_Shape` sends every corner in every picture anew. For 500 shapes that is fine. For a city it isn’t.

FighterVex calculates all corners **once**, sorts them by their picture, and sends them to the memory of the graphics card. Then one call says: “Draw everything with picture 12.” For a map with 80 pictures that makes about 80 calls, no matter how large it is. Only walls and floors that move are sent again.

---

## Part 5: Idea 3: rooms carry the sound

In your game all enemies hear every shot. In FighterVex the noise walks: from your room through all openings into the neighbor rooms, from there into theirs. A closed door stops it. This is the flood from chapter 30: *mark this room, and do the same with all neighbors that aren’t marked yet.*

---

## Part 6: Idea 4: four computers, one world

This is the hardest part. A message over the internet needs perhaps 50 milliseconds, that is three pictures. Some messages get lost, some overtake each other. How can four people play in the **same** world?

**One computer decides.** It is called the host. Only there do the enemies think. All others are clients and show copies.

**Two kinds of messages.** Places are sent 30 times per second. If one gets lost, that doesn’t matter, because the next one is newer anyway. But “the door opens” happens only once. If this message gets lost, the door is closed for you and open for the others! So events get a number and are repeated until the other side confirms them.

**Old news is thrown away.** Every packet has a number. If packet 7 arrives after packet 8, it is too late. Our program shows this with numbers of 16 bits, where 0 comes after 65,535:

**`WEEK097/order.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Numbers:
  dw        65533, 65534, 65535, 1, 0, 2                        ; as they arrive
Numbers_End:
Form_New:
  db        "%5d is new", 10, 0                                 ; line for a new packet
Form_Old:
  db        "%5d comes too late", 10, 0                         ; line for an old packet

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sorts out packets that come too late.
;
; @details After 65535 comes 0, because the number has 16 bits.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Numbers]                                      ; begin with the first packet
  movzx     r12d, word [rbx]                                    ; load its number
  dec       r12d                                                ; the one before was the last one
.main_Next:
  movzx     r13d, word [rbx]                                    ; load the number of the packet
  mov       eax, r13d                                           ; copy it
  sub       eax, r12d                                           ; how far is it from the newest?
  cmp       ax, 0                                               ; only 16 bits, with a sign
  jle       .main_Late                                          ; branch if it is not newer
  mov       r12d, r13d                                          ; it is the newest one now
  lea       rcx, [Form_New]                                     ; load address of the line
  jmp       .main_Show                                          ; show it
.main_Late:
  lea       rcx, [Form_Old]                                     ; load address of the line
.main_Show:
  mov       edx, r13d                                           ; load the number
  call      printf                                              ; write the line
  add       rbx, 2                                              ; go to the next packet
  lea       rax, [Numbers_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 order
Built: order.exe
PS> .\order.exe
65533 is new
65534 is new
65535 is new
    1 is new
    0 comes too late
    2 is new
```

**Softly, please.** If a copy jumped to its new place 30 times per second, it would tremble. So it goes only a part of the way in each picture. You know this from the magnet in chapter 63:

**`WEEK097/soft.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Places:
  dd        0.0, 60.0, 60.0, 120.0                              ; what the host says
Places_End:
Part:
  dd        0.5                                                 ; part of the way in each picture
Form:
  db        "host %4.0f   copy %6.2f", 10, 0                    ; one line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Copy:
  resd      1                                                   ; place of the copy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a copy to the place that the host sends.
;
; @details The host speaks at every second picture only.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Places]                                       ; begin with the first place
.main_Place:
  mov       r12d, 2                                             ; two pictures for each place
.main_Picture:
  movss     xmm0, [rbx]                                         ; load the goal
  subss     xmm0, [Copy]                                        ; way to it
  mulss     xmm0, [Part]                                        ; only a part of it
  addss     xmm0, [Copy]                                        ; from the old place
  movss     [Copy], xmm0                                        ; the copy is there now
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [Copy]                                        ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  call      printf                                              ; show the line
  dec       r12d                                                ; one picture less
  jnz       .main_Picture                                       ; repeat
  add       rbx, 4                                              ; go to the next place
  lea       rax, [Places_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Place                                         ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 soft
Built: soft.exe
PS> .\soft.exe
host    0   copy   0.00
host    0   copy   0.00
host   60   copy  30.00
host   60   copy  45.00
host   60   copy  52.50
host   60   copy  56.25
host  120   copy  88.12
host  120   copy 104.06
```

**Trust nobody.** A packet can come from anybody, with any numbers in it. A number that is too large would be an index far outside of a table, and somebody could take over your computer. So FighterVex checks the size, the sender, a secret key and every single number before it uses anything.

> **Stop and predict**
>
> Two players take the same medikit in the same moment. On both screens it disappears. Who got it, and who should decide that?

There are several fair answers! The host could decide, but then you notice the delay when you take things. In FighterVex everybody may take their own copy of an item, so nobody has to wait or argue. **In a network game the hardest questions aren’t about technology. They are about what is fair.**

---

## Part 7: What is the same everywhere

Look into any file of FighterVex and you will find your own habits again:

- A header says what the file does. Each function says what it needs and what it gives.
- Every line has a comment, all in one column.
- Tables describe, code only executes. The list of enemies is a file with no code at all.
- Nothing about a level is in the code. The map decides.
- One file speaks to the system: `win_platform.asm` on Windows, `platform.asm` on Linux. All others don’t even know on which one they run.

And there is something that you don’t see at first: **tests**. Programs start the game, press keys, and compare what comes out. Nobody can hold 23,000 lines in their head. The tests remember what everybody else forgets.

---

## Part 8: The code of this lesson

The first packet counts always, so we say that the one before it was the last:

**`WEEK097/order.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Numbers:
  dw        65533, 65534, 65535, 1, 0, 2                        ; as they arrive
Numbers_End:
Form_New:
  db        "%5d is new", 10, 0                                 ; line for a new packet
Form_Old:
  db        "%5d comes too late", 10, 0                         ; line for an old packet

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sorts out packets that come too late.
;
; @details After 65535 comes 0, because the number has 16 bits.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Numbers]                                      ; begin with the first packet
  movzx     r12d, word [rbx]                                    ; load its number
  dec       r12d                                                ; the one before was the last one
.main_Next:
  movzx     r13d, word [rbx]                                    ; load the number of the packet
  mov       eax, r13d                                           ; copy it
  sub       eax, r12d                                           ; how far is it from the newest?
  cmp       ax, 0                                               ; only 16 bits, with a sign
  jle       .main_Late                                          ; branch if it is not newer
  mov       r12d, r13d                                          ; it is the newest one now
  lea       rcx, [Form_New]                                     ; load address of the line
  jmp       .main_Show                                          ; show it
.main_Late:
  lea       rcx, [Form_Old]                                     ; load address of the line
.main_Show:
  mov       edx, r13d                                           ; load the number
  call      printf                                              ; write the line
  add       rbx, 2                                              ; go to the next packet
  lea       rax, [Numbers_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Open the folder of FighterVex, if you have it. Find the function that corresponds to your `Move_Body`.
> 2. Read only the headers of all files. That takes ten minutes, and afterwards you know the plan.
> 3. Pick one function with less than 30 lines and explain it to somebody, line by line.

---

## Part 9: Common mistakes

- **Reading a large program from line 1 to the end.** Nobody does that. Begin with one question: “What happens when I press E?” Then follow the calls.
- **Making it quick before it works.** Your engine without a grid was right first. Then you can measure if it is too slow at all.
- **Changing two things at once.** If something breaks then, you don’t know which one it was.

See every line of the programs of this chapter at work in [WEEK097a.md](WEEK097a.md).

---

## Part 10: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. How many tests?

A map has 6,400 lines and 50 bodies. Each body tests its place twice per picture. How many tests is this without a grid? And with a grid, if each square has 8 lines on average?

### 2. Which kind of message?

Which of these can get lost without harm (L), and which must arrive (M)?

\_\_\_\_\_\_\_\_ the place of a player

\_\_\_\_\_\_\_\_ a door begins to open

\_\_\_\_\_\_\_\_ the level is finished

\_\_\_\_\_\_\_\_ the angle of an enemy

\_\_\_\_\_\_\_\_ an enemy is dead

\_\_\_\_\_\_\_\_ a puff of dust at a wall

### 3. Count first, then fill

Five lines touch these squares: line 0: A, B. Line 1: B. Line 2: B, C. Line 3: C. Line 4: A. How many places does each list need? Where does each one begin, if they lie one behind the other? Write down the whole memory.

### 4. Be the repair shop

`broken.asm` sorts packets with a simple comparison. It works for a while, about half an hour at 30 packets per second. Then every packet comes “too late”. Why, and what is the solution?

### 5. Cells

Write `cells.asm`. Squares are 128 units large, and 16 lie in each row. Calculate column, row and number of the square for four places. Which instruction replaces the division?

```powershell
PS> ..\engine\build.ps1 cells
Built: cells.exe
PS> .\cells.exe
column  0  row  0  cell   0
column  1  row  0  cell   1
column  7  row  5  cell  87
column 15  row 15  cell 255
```

### 6. Soft copies

Write `soft.asm`. The copy goes half of the way in each picture. Then try 0.1 and 1.0. Which one trembles, and which one is always late? There is no perfect answer here, only a good compromise.

### 7. Follow a call

In your own engine: you press E in front of the lift. Write down all functions that run, one below the other, from `Step_Level` down to the place where the floor changes. How many are there? In which files are they?

### 8. For the game

Now you decide. Choose **one** thing that your engine doesn’t have yet, and write a plan for it on one page: which data, which functions, in which order, how to test it. Ideas: a third weapon, keys for doors, a grid, animated walls, noise that walks from room to room. Then build it, in small steps, and test after each one.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 11: Review

1. Why does a grid make the game quicker?
2. What is counted in the first round, and why?
3. Why does one computer decide for all?
4. Which messages must be repeated?
5. Why is every number from the network checked?
6. How do you begin to read a large program?
7. *Chapter 58:* How many questions does a tree with 1,000 leaves need?
8. *Chapter 16:* Which numbers do 16 bits with a sign hold?
9. *Chapter 67:* What is an event?

---

## Part 12: The Programs of This Week

All programs of this chapter lie in the folder `WEEK097`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK097
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: after 65535 all packets are old. |
| [cells.asm](cells.asm) | Solution: finds the cell of the grid for some places. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the difference counts, as 16 bits with a sign. *(solution of an exercise)* |
| [order.asm](order.asm) | Solution: tells new packets from old ones, also after 65535. |
| [soft.asm](soft.asm) | Solution: a copy follows the places of the host softly. |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK097a.md](WEEK097a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [68-tour.pdf](../textbook/steps/68-tour.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A large program is many small ones.
2. A grid means that you only ask your neighbors.
3. Few calls with much data are fast.
4. Computers in a network must agree on every step.
5. Read code from the outside to the inside.

---

## Glossary

|                   |                                                    |
| ----------------- | -------------------------------------------------- |
| **host**          | The computer that decides.                         |
| **client**        | A computer that shows what the host has decided.   |
| **packet**        | A message that travels as one piece.               |
| **spatial index** | A table or a tree that knows what is near a place. |

---

## Additional Resources

- [Slides of this week](WEEK097-SLIDES.pdf)
- [Every step in GDB](WEEK097a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/68-tour.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 96](../WEEK096/WEEK096.md) | [All weeks](../README.md#syllabus) | [Week 98](../WEEK098/WEEK098.md)
