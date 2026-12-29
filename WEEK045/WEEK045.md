# Week 45: Project: A Text Adventure, Planning a World as a Table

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

- Build a program with seven functions
- Store a whole world in tables
- Explain why a good engine knows nothing about the world
- Make the world larger without touching the code

This week belongs to **Chapter 33: Project: a text adventure** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 44

Last week was about *Finding Mistakes Like a Professional: Seven Steps and Three Cases*. You should be able to explain these sentences in your own words:

- Make the mistake happen again before you repair it
- Look at the facts, do not guess
- break with if stops in the right round
- watch stops when a register or a byte changes
- A test finds the same mistake again tomorrow

---

Around 1976 Will Crowther, a programmer who loved caves, wrote a game without a single picture. The computer described a place in words, and you typed what you wanted to do. People forgot to eat while they played it. It was called *Adventure*, and a whole kind of games has its name from it.

You will write one now. It is the largest program so far, and it teaches the most important idea of this book.

---

## Part 1: The game

```powershell
Type n, s, w, e to walk, t to take, b for the bag, q to quit.

== Lobby ==
A dead screen. Rain at the window.

== Corridor ==
Cables hang from the ceiling. Somewhere a fan runs.
The door is locked. A small red light waits for a card.

== Office ==
Cold coffee. Somebody left in a hurry.
You see a keycard.
You take a keycard.
You carry a keycard.
```

This is what the game writes. In between you type letters: `n`, `s`, `w` and `e` to walk, `t` to take what lies there, `b` to look into your bag, and `q` to quit. Somewhere in this building is a server room. Its door is locked.

![Figure](img/WEEK045-FIG01.svg)

*The building from above. North is up.*

---

## Part 2: The wrong way

How would you begin? Many people write this: *if the player is in the lobby and types n, go to the corridor. If the player is in the corridor and types w, go to the office…* That works. For five rooms and four directions it needs twenty questions, each with a `cmp`, a jump and a text. For a hundred rooms it needs hundreds, and all of them are nearly the same. And if you want to move a door, you have to change the program.

---

## Part 3: The right way: a table

Look at the building with other eyes. What does the program have to know about a room? Its name, its text, and where the four ways lead. That is all. And that is not code. It is **data**:

**`WEEK045/adventure.asm`**

```nasm
Rooms:
  dq        Name_0, Text_0                                      ; room 0
  dd        1, -1, -1, -1                                       ; north, south, west, east
  dq        Name_1, Text_1                                      ; room 1
  dd        4, 0, 2, 3                                          ; north, south, west, east
  dq        Name_2, Text_2                                      ; room 2
  dd        -1, -1, -1, 1                                       ; north, south, west, east
  dq        Name_3, Text_3                                      ; room 3
  dd        -1, -1, 1, -1                                       ; north, south, west, east
  dq        Name_4, Text_4                                      ; room 4
  dd        -1, 1, -1, -1                                       ; north, south, west, east
```

Each room has 32 bytes: two addresses with 8 bytes each, and four numbers with 4 bytes each. The number says which room lies behind the way, and −1 means that there is only a wall. Read room 1, the corridor: north leads to room 4, south to room 0, west to 2 and east to 3. Compare it with the map.

The names at the top of the program say where each part of a room lies:

**`WEEK045/adventure.asm`**

```nasm
NAME                          equ 0                             ; in both: address of its name
TEXT                          equ 8                             ; in a room: address of its text
WAYS                          equ 16                            ; in a room: the four ways
ROOM_SIZE                     equ 32                            ; bytes of one room
WHERE                         equ 8                             ; in a thing: number of its room
ITEM_SIZE                     equ 16                            ; bytes of one thing
ITEMS                         equ 2                             ; number of things
NO_WAY                        equ -1                            ; there is only a wall
BAG                           equ -2                            ; the thing is in the bag
START                         equ 0                             ; first room
GOAL                          equ 4                             ; last room, it is locked
KEY                           equ 0                             ; thing that opens it
```

Things have a table too. A thing has a name, and the number of the room in which it lies. When you take it, nothing is moved. **Only this number changes**, to −2, and we have agreed that −2 means “in the bag”. The bag is just another place.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK045`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK045
```

| Program | What it does |
| --- | --- |
| [adventure.asm](adventure.asm) | Project: a text adventure whose world is only data. |
| [drop.asm](drop.asm) | The adventure with a letter to put things down. *(solution of an exercise)* |
| [larger.asm](larger.asm) | Solution: the same program with one room and one thing more. *(solution of an exercise)* |
| [locks.asm](locks.asm) | The adventure with a lock for every room. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 adventure.asm
PS> gcc adventure.obj -o adventure.exe
PS> .\adventure.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK045a.md](WEEK045a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [33-adventure.pdf](../textbook/steps/33-adventure.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A world is data, not code.
2. A chain of comparisons grows with every room, a table does not.
3. One row for one room.
4. Plan the map on paper first.

---

## Additional Resources

- [Slides of this week](WEEK045-SLIDES.pdf)
- [Every step in GDB](WEEK045a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/33-adventure.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 44](../WEEK044/WEEK044.md) | [All weeks](../README.md#syllabus) | [Week 46](../WEEK046/WEEK046.md)
