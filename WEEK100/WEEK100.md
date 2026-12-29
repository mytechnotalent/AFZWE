# Week 100: A Second Room: Connecting Rooms, a Door and a Window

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

- Connect two rooms
- Build a door with one command
- Build stairs that you can walk up
- Cut a window into a wall

This week belongs to **Chapter 71: A second room, a door and stairs** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 99

Last week was about *A First Room: Four Clicks, One World*. You should be able to explain these sentences in your own words:

- A sector is a closed shape
- 64 units are one large tile
- Floor, ceiling and light belong to the sector
- A map needs a player start
- Save, build, play, and do it again

---

One room is a box. Two rooms are a story: What is behind the door? In this chapter you build a second room, a door between them, a window and stairs.

Continue with your map, or open `WEEK099/room.wad` and save it under a new name.

---

## Part 1: The plan

![Figure](img/WEEK100-FIG01.svg)

*Everything lies on a grid of 32 units.*

A wall between two rooms is no thing at all. It is a **gap**: 32 units with nothing in them. The door is a small sector in this gap. The window is one, too.

---

## Part 2: Room 2

1. Press `]` until the grid says `32 mp`.
2. Turn the mouse wheel until the picture is so near that you see the single squares well, about 80 % or more.
3. Press Ctrl+D and draw the second room, from X = 544 to X = 1056. It is as deep as the first one.

Why so near? **UDB helps you too much.** A click close to an old line jumps onto it. From far away, 32 units are only a few pixels, and your new room sticks to the old one, without any gap. If that happens: Ctrl+Z, go nearer, once more.

Set the sector: ceiling 160, floor 0, light 160, floor picture `OMETLA04`, ceiling `OBASEL37`. Its walls get `OCONCI30`.

---

## Part 3: The door

Draw a small rectangle into the gap: from X = 512 to 544, and from Y = 128 to 256. Now it touches both rooms. Four corners, and click on the first one again.

![Figure](img/WEEK100-FIG02.png)

*Room 2, the window at the top and the door below it, still without textures.*

See what UDB did: the long walls were **split**. Where the door touches a room, the line has turned gray. **It has two sides now**, one in the room and one in the door. You can look through it.

And now the magic. Press S, click on the small sector, and choose **Make Door** in the menu **Sectors**, or press Shift+D:

![Figure](img/WEEK100-FIG03.png)

*One command makes a door out of any sector.*

Type `ODOORE01` below **Door**, `OIRONJ22` below **Track**, `OBASEL37` below **Ceiling**, `OHEXAA01` below **Floor**, and set all check marks for actions and texture offsets. Press OK.

Is it magic? Of course not. Look at what the command has done, and you will recognize it from chapter 62:

- It has set the **ceiling to the height of the floor**. The room is closed because it is 0 units high.
- It has given both long lines the **action 1**: use, open, wait, close.
- Above the opening is now a high **upper** wall, with the picture of the door. It is no thing that moves: the ceiling rises, and the picture shrinks.
- Left and right are the two short sides. They stay still while the door goes up.

> **Stop and predict**
>
> The ceilings beside the door are at 128 and 160. How high does the door open? You find the rule in `Use_Door` of chapter 62.

To the lower one, minus 4: 124. So there is always an edge that shows where the door is.

---

## Part 4: The window

A window is a sector in the wall whose floor is higher and whose ceiling is lower. Draw a rectangle from X = 512 to 544 and from Y = 288 to 352. Then set its floor to 40 and its ceiling to 96, with the pictures of the first room.

Now there are two openings, and around them something is missing: the piece of wall **below** the window and the piece **above** it. That is what lower and upper textures are for. Press L and right-click the line between room 1 and the window. On the side of the **room**, type `OBASEL33` for upper and lower. On the other line of the window, take `OCONCI30`.

The player can see through it and shoot through it, but not walk: 40 is higher than 24. One small sector, and suddenly the player knows that there is a second room. **A good level shows you things before you can reach them.**

---

## Key Takeaways

1. Rooms that touch share a line with two sides.
2. A door is a sector whose ceiling lies on the floor.
3. An action on a line makes it work.
4. A window is a high floor and a low ceiling.

---

## Additional Resources

- [Slides of this week](WEEK100-SLIDES.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 99](../WEEK099/WEEK099.md) | [All weeks](../README.md#syllabus) | [Week 101](../WEEK101/WEEK101.md)
