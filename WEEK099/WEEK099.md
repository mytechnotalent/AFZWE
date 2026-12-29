# Week 99: A First Room: Four Clicks, One World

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

- Draw a sector
- Set height, light and textures
- Set the start of the player
- Play your own map in your own engine

This week belongs to **Chapter 70: A first room** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 98

Last week was about *Ultimate Doom Builder, OTEX and Freedoom: Setting Up Your Map Workshop*. You should be able to explain these sentences in your own words:

- The editor makes the map, the WADs bring the pictures, the engine plays it
- Set up the game configuration once
- Choose the format of the engine for every new map
- Texture names tell what they show
- Always read the license

---

One room, one player, nothing else. It takes five minutes. And at the end you will stand in a place that you made, in an engine that you made.

---

## Part 1: Units

How large is a room? You need a feeling for the numbers:

| **What**                    | **Units**  |
| --------------------------- | ---------- |
| player: width and height    | 32 and 56  |
| eyes of the player          | 41         |
| highest step                | 24         |
| a texture: width and height | mostly 128 |
| a picture of a floor        | 64 × 64    |
| comfortable door            | 128 wide   |
| normal room: height         | 128        |

Rule of thumb: 32 units are about one meter. Real houses feel too narrow in a game, because you run. **Make everything twice as wide as you first think.**

---

## Part 2: Drawing

Our room is 512 units wide and 384 deep.

1. Look at the status line: the grid must say `64 mp`. If not, press `[` or `]`.
2. Press Ctrl+D.
3. Click on four corners. Begin at the center of the grid, go up, to the right, down. While you draw, the length stands next to each line.
4. Click on the first corner again. The room is closed.

![Figure](img/WEEK099-FIG01.png)

*Three lines are there. The numbers are the lengths. The little strokes point into the room.*

Look at the little strokes in the middle of each line. They show the **front side**. We went around with the clock, so the inside is always on the right hand. You know this from chapter 55. If you go the other way around, UDB turns the lines for you.

> **Stop and predict**
>
> You didn’t click on the first corner again, but beside it. Have you made a room? What does the editor see?

No. A sector needs a closed line around it. As long as there is a gap, there are only lines in empty space. **In UDB the floor picture tells you:** if you see it, the room exists.

---

## Part 3: Heights, light, textures

Press S for sectors and right-click into the room:

![Figure](img/WEEK099-FIG02.png)

*Everything that a sector knows. You wrote the code that reads this.*

You read this window with other eyes than most people: these are the 26 bytes of a `SECTORS` entry. Type in for our first room:

| **Field**      | **Value**  | **Meaning**                    |
| -------------- | ---------- | ------------------------------ |
| Ceiling height | 128        | normal                         |
| Floor height   | 0          | here everything begins         |
| Brightness     | 160        | 255 is very bright, 0 is black |
| Floor          | `OHEXAA01` | plates with six corners        |
| Ceiling        | `OBASEL37` | plates with a cross            |

Now the walls. Press L for lines, and click all four lines, one after the other. They turn orange-red: they are **selected**. Right-click one of them, and type `OBASEL33` below **Middle** on the **Front side**. It counts for all four.

![Figure](img/WEEK099-FIG03.png)

*The window of a line. This one is the door of the next chapter: it has two sides and an action.*

A line with only one side needs just the middle texture. Upper and lower ones come with the second room.

---

## Part 4: The player

Press T for things. Right-click into the room at the left. A new thing appears, and with it its window. In the list, **Player Starts**, choose **Player 1 start**. Its number is 1, you know it from chapter 63.

![Figure](img/WEEK099-FIG04.png)

*Angle 270 looks to the south. We want 0, to the east.*

Set the angle to 0 and press OK. **Without a player 1 start there is no game**: your engine doesn’t know where to put you, and says so.

---

## Part 5: Look, save, play

Press W. The mouse now turns your head, and the keys E, S, D and F fly. (Not W, A, S and D. It takes some getting used to.) Press W again to go back.

Press Ctrl+S and save the map as `my_map.wad` in a folder next to `engine` and `wads`, for example `my_maps`. Then the great moment. In this folder:

```powershell
PS> ..\67-sound\game.exe my_map.wad
```

![room](room.png)

*Your first room, in your own engine.*

If the program isn’t there yet, build it first, as in chapter 67. The finished map of this chapter is `WEEK099/room.wad`.

### What has just happened?

Think for a moment about the way from your click to this picture:

1. UDB wrote four corners, four lines, four sides, one sector and one thing.
2. `Add_Wad` found the lumps, and `Load_Map` turned them into lists (chapter 54, chapter 55).
3. A tree cut the floor into leaves. Here one leaf is enough (chapter 58).
4. `Paint_Wall` put `OBASEL33` together from its patches (chapter 56).
5. Your walls became triangles, and your shader gave them light (chapter 57, chapter 59).

**There is no step in it that you couldn’t explain.** Few people in the world can say that about the game they play.

> **Try it**
>
> 1. Make the room 64 units high. How does it feel? And with 512?
> 2. Set the light to 80, then to 255. Which one is scary?
> 3. Move the start to a corner and let the player look into the room. UDB: hold the right mouse button on the thing and pull.

---

## Part 6: Common mistakes

- **“A WAD file or the map is missing.”** The name of the file is wrong, the level isn’t called MAP01, or there is no player 1 start.
- **The player stands outside of the room.** The start must be inside, at least 16 units away from every wall.
- **The wall has holes to the empty space.** A texture is missing. Its field shows only `-`.
- **The room is there, but no floor picture.** It isn’t closed. Look at the corners from very near.

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Calculate a room

A room should be 16 by 12 meters, and 4 meters high. How many units is that? How often does a texture with 128 units fit along the long wall? And how often does a floor picture lie in the room?

### 2. Which fields?

The editor writes 26 bytes for our room. Fill in the values. How many bytes does each one have?

| **Field**              | **Value** | **Bytes** |
| ---------------------- | --------- | --------- |
| floor height           |           |           |
| ceiling height         |           |           |
| picture of the floor   |           |           |
| picture of the ceiling |           |           |
| light                  |           |           |
| special                |           |           |
| tag                    |           |           |

### 3. Be the repair shop

A friend sends you a map and says: “Your engine is broken, it closes at once.” List three things in the map that you would check, in the best order.

### 4. A room with six corners

Draw a room with six corners, like a cell of a beehive. Give it other textures. Does your engine need any change?

### 5. A pillar

Draw a square with 64 units in the middle of your room. Now it is a sector inside of a sector. Press S, click it, and press Del. What is it now? Walk around it in your engine.

### 6. Two lights

Draw a square with 128 units, but keep it as a sector. Set its light to 240, its ceiling 8 units higher, and give this ceiling `OLGHTG12`. Which field of its four lines must you fill now, on which side?

### 7. Angles

At which angle does the player look to the north, to the west, to the north-east? Put the start in the middle and test all three.

### 8. For the game

Build the first room of your own plan from the last chapter. Change it until you like standing in it. Give it one thing that nobody forgets: a light, a pillar, a strange form. Every good level is remembered for one place.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. When do lines become a sector?
2. What do the little strokes at the lines show?
3. Which texture does a line with one side need?
4. What must every map have?
5. Why does your engine need no change for a room with six corners?
6. How high may a step be?
7. *Chapter 58:* Why is a floor cut into leaves?
8. *Chapter 57:* What are u and v?
9. *Chapter 63:* Which angle is east?

---

## Key Takeaways

1. A sector is a closed shape.
2. 64 units are one large tile.
3. Floor, ceiling and light belong to the sector.
4. A map needs a player start.
5. Save, build, play, and do it again.

---

## Glossary

|               |                                                            |
| ------------- | ---------------------------------------------------------- |
| **map unit**  | The measure of the editor. About 32 are one meter.         |
| **to select** | To mark something, so that the next command counts for it. |
| **snap**      | A click jumps to the nearest point of the grid.            |

---

## Additional Resources

- [Slides of this week](WEEK099-SLIDES.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 98](../WEEK098/WEEK098.md) | [All weeks](../README.md#syllabus) | [Week 100](../WEEK100/WEEK100.md)
