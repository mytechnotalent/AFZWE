# Week 98: Ultimate Doom Builder, OTEX and Freedoom: Setting Up Your Map Workshop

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

- Say which program does what: editor, WADs, engine
- Set up Ultimate Doom Builder
- Find textures by their names
- Explain what you may do with the work of others

This week belongs to **Chapter 69: Ultimate Doom Builder, OTEX and Freedoom** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 97

Last week was about *A Tour of the Real FighterVex: Reading a Large Program*. You should be able to explain these sentences in your own words:

- A large program is many small ones
- A grid means that you only ask your neighbors
- Few calls with much data are fast
- Computers in a network must agree on every step
- Read code from the outside to the inside

---

Your engine is finished, and it knows nothing about any level. That was hard work, and here is the reward: **from now on you build worlds without a single line of assembler.** The tool for it is Ultimate Doom Builder, short **UDB**. People who love old games have developed it for more than twenty years, and it is free.

---

## Part 1: Who does what?

![Figure](img/WEEK098-FIG01.svg)

*The editor writes one small file. The engine reads three.*

- **UDB** draws maps. It only writes **your** WAD, with the lists from chapter 55.
- **OTEX** has the pictures for walls and floors. Ola Björling, called ukiro, painted them.
- **Freedoom** has everything else: enemies, weapons, items, letters, sounds and the 256 colors. Hundreds of people work on it, so that everybody can have a free game.
- **Your engine** puts it all together.

Your map doesn’t contain a single picture. It only says names, such as `OBASEL33`. That is why it is so small: the finished map of this part has less than 4,000 bytes. It also means: **whoever gets your map needs the same two WADs.**

### May I do that?

Pictures and sounds belong to the people who made them. You may use them only as they allow. Both licenses lie next to the WADs in `wads`. Read them! It takes five minutes:

- Freedoom: you may use, change and pass it on, even sell it, as long as you keep its license text with it.
- OTEX: you may use it in your free maps and pass it on. Say who made it. You may not earn money with it.

Real game studios have whole departments for this question. **Ask it before you begin, not when you are done.**

---

## Part 2: Setting it up, once

Get UDB from its page on GitHub: look for “Ultimate Doom Builder” and “Releases”. Unpack it, for example into `C:\udb`, and start `Builder.exe`.

UDB can work for many games. You must tell it which one you mean, and where the pictures are:

1. Press F6. The window **Game Configurations** opens.
2. Look for **Doom: Doom 2 (Doom format)** in the list on the left. Set its check mark and click its name. Take care: there are also “Boom: Doom 2” and others.
3. On the tab **Resources**, press **Add resource** and choose `freedoom2.wad` from the folder `wads`.
4. Press **Add resource** again and choose `otex.wad`.
5. Press OK.

![Figure](img/WEEK098-FIG02.png)

*These two files must be there. Yours lie in another folder, of course.*

> **Stop and predict**
>
> Both WADs have a list of textures. Which file wins if both have a picture with the same name? Read the text below the list in the picture. You also know the rule from chapter 54.

“Lower items override higher items”: the later one wins. It is the same rule as in your engine, because both do what Doom did in 1993.

---

## Part 3: A new map

Press Ctrl+N. This window asks what you want to build:

![Figure](img/WEEK098-FIG03.png)

*The level name must be MAP01, because your engine looks for it.*

The gray entries are your two WADs. If they are missing, go back to F6. Press OK, and you see an empty grid. Here your world begins.

---

## Part 4: The window

![Figure](img/WEEK098-FIG04.png)

*The finished map of this part, in the mode for things.*

On the left are the tools. In the middle is the map from above, with north at the top. At the bottom you see what is under the mouse, how fine the grid is, how large the picture is, and the place of the mouse in units.

UDB has **modes**. In each one you can only touch one kind of thing. You know all four kinds:

| **Key** | **Mode** | **You touch**                  |
| ------- | -------- | ------------------------------ |
| V       | Vertices | corners                        |
| L       | Linedefs | lines, and both of their sides |
| S       | Sectors  | rooms                          |
| T       | Things   | player, enemies, items         |

**A right click opens a window with all numbers of the thing under your mouse.** That is the most important sentence of this part. And these keys help you in all modes:

|             |                                               |
| ----------- | --------------------------------------------- |
| Ctrl+D      | Draw lines.                                   |
| `[` and `]` | Grid coarser, grid finer.                     |
| mouse wheel | Closer and farther. Home shows the whole map. |
| W           | Look at the map in 3D. W again leads back.    |
| Ctrl+Z      | Undo. As often as you like, so be brave!      |
| F4          | Look for mistakes.                            |
| Ctrl+S      | Save. Do it often.                            |

---

## Part 5: How to find a texture

OTEX has more than 3,000 pictures. Its author has given them names with a system. The first letter is always `O`. Then comes the family, and at the end a number for the variant:

| **Name**   | **Where** | **What you see**        |
| ---------- | --------- | ----------------------- |
| `OBASEL33` | wall      | metal plates of a base  |
| `OCONCI30` | wall      | concrete                |
| `OTECHA02` | wall      | technical parts         |
| `OIRONJ22` | wall      | rusty iron              |
| `ODOORE01` | wall      | a door                  |
| `OSWTCHE6` | wall      | a switch                |
| `OSPRTA40` | wall      | the front of a step     |
| `OHEXAA01` | floor     | plates with six corners |
| `OMETLA04` | floor     | metal with a pattern    |
| `OLGHTG12` | ceiling   | lamps                   |

You can type a name, or click on a picture in the window of a line or a sector. Then all pictures appear, with a field to filter them by name.

> **Try it**
>
> 1. Set up UDB as described and make a new map. Are both WADs in the list?
> 2. Open `wads/book.wad` with Ctrl+O. You know this map from all chapters since chapter 55! Press W and fly through it.
> 3. Go to the mode for sectors and hold the mouse over the lift. Which tag does it have?

---

## Part 6: Common mistakes

- **UDB shows warning pictures instead of textures.** The resources are missing. Press F2 and add both WADs to this map.
- **The wrong configuration.** “UDMF” is another file format. Your engine can’t read it. In the status line below must stand “Doom: Doom 2 (Doom format)”.
- **The WAD is open in the engine and in UDB.** That is no problem: your engine reads the file once and closes it. Start it again after you have saved.

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Who is responsible?

Editor (E), your map (M), OTEX (O), Freedoom (F) or engine (N)? Who

decides how high a room is

has the picture of the shotgun

has the picture of the concrete wall

moves a door

checks for missing textures

says where the imp stands

has the sound of the door

### 2. Four modes

Which key do you press, and what do you click? **a)** A lamp is in the wrong place. **b)** A wall needs another texture. **c)** The ceiling is too low. **d)** A corner should move by 32 units. **e)** A room is too dark.

### 3. Read a line

In `book.wad`, find the exit switch. Right-click its line. Write down: action, texture and which side it has. Why does it have no back side?

### 4. Three of each

Look for three textures and three floors that fit together for each of these places: a cellar, a laboratory, a temple. Write down their names. You will need them.

### 5. Bytes of a map

A map has 40 corners, 52 lines, 74 sides, 9 sectors and 12 things. How many bytes are the five lists? The sizes are in chapter 55. How many times would it fit on a disk with 1,474,560 bytes?

### 6. Look over somebody’s shoulder

Open `freedoom2.wad` and choose MAP01. A professional map! Count: how many different heights of the floor do you find around the start? How many different textures? Don’t change anything.

### 7. May I?

Yes or no? **a)** You put your free map with OTEX textures on a web page and say who made them. **b)** You sell a game with OTEX textures. **c)** You sell a game with Freedoom sounds and enclose the license. **d)** You take the pictures of a game that you have bought and put them into your map on the web.

### 8. For the game

Plan your own level on squared paper, one square for 64 units. Not more than five rooms. Mark the start, the exit, one door, and one place where the player can see something without reaching it yet. Then show the plan to somebody, and let them walk with a finger from the start to the exit. Where do they hesitate?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. Which file does UDB write, and what is in it?
2. Why is a map so small?
3. What does your map need so that a friend can play it?
4. Which three things must be right in the window for a new map?
5. What does a right click do?
6. Which key makes the grid finer?
7. *Chapter 55:* What are the five lists of a map?
8. *Chapter 56:* What is a patch?
9. *Chapter 54:* How long can the name of a lump be?

---

## Key Takeaways

1. The editor makes the map, the WADs bring the pictures, the engine plays it.
2. Set up the game configuration once.
3. Choose the format of the engine for every new map.
4. Texture names tell what they show.
5. Always read the license.

---

## Glossary

|                  |                                                              |
| ---------------- | ------------------------------------------------------------ |
| **level editor** | A program for drawing maps.                                  |
| **resource**     | A file with pictures and sounds that a map uses.             |
| **license**      | The text that says what you may do with the work of others.  |
| **mode**         | A state of a program in which the same key or click means something else. |

---

## Additional Resources

- [Slides of this week](WEEK098-SLIDES.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 97](../WEEK097/WEEK097.md) | [All weeks](../README.md#syllabus) | [Week 99](../WEEK099/WEEK099.md)
