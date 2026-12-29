# Week 101: A Second Room: Stairs and Finding What You Forget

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

- Connect two rooms
- Build a door with one command
- Build stairs that you can walk up
- Cut a window into a wall

This week belongs to **Chapter 71: A second room, a door and stairs** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 100

Last week was about *A Second Room: Connecting Rooms, a Door and a Window*. You should be able to explain these sentences in your own words:

- Rooms that touch share a line with two sides
- A door is a sector whose ceiling lies on the floor
- An action on a line makes it work
- A window is a high floor and a low ceiling

---

## Part 1: Stairs

A step is a sector whose floor is a little higher. We cut three of them from room 2:

1. Press Ctrl+D. Click on the upper wall at X = 864 and on the lower wall at the same X. Then **right-click** to end the drawing. The line has cut the room into two.
2. Do the same at X = 896 and at X = 928.
3. Set the floors of the new sectors: 16, 32 and 48.

![Figure](img/WEEK101-FIG01.svg)

*The steps from the side. The red pieces need a picture.*

The front of a step is the **lower** wall of the line. Select the three lines with L, right-click one, and type `OSPRTA40` below **Lower**. On which side? On the one that stands lower, for only from there you see it. If you aren’t sure, press F4.

![Figure](img/WEEK101-FIG02.png)

*Here it is the back side, because the line was drawn that way.*

---

## Part 2: F4 finds what you forget

Nobody remembers all upper and lower textures. The machine does. Press F4 and **Start Analysis**:

![Figure](img/WEEK101-FIG03.png)

*This is what you want to see: “No errors were found.”*

If there is a line in the list, click it, and UDB shows you the place. “Linedef 15 has missing lower texture (back side)” tells you all that you need: which line, which field, which side. **Do this before every test.** It is the same as reading the messages of NASM.

![rooms](rooms.png)

*Through the door, and there are the stairs.*

The finished map is `WEEK101/rooms.wad`. Now you know the whole trick of this format: **everything is a sector.** A door, a window, a step, a lamp, a lift. Only the numbers differ.

> **Try it**
>
> 1. Make the first step 32 high instead of 16. What happens, and which function of your engine says no?
> 2. Give the window the ceiling height 40, the same as its floor. What do you see?
> 3. Give the door the action 31 instead of 1, on both sides. What is different?

---

## Part 3: Common mistakes

- **The new room sticks to the old one.** You were too far away. Undo, and turn the mouse wheel.
- **The door doesn’t open.** The action is missing on the side where you stand, or the line lies the wrong way around: its front must point to the room. Press F in the mode for lines to turn it.
- **The pictures beside the door rise with it.** Textures hang from the ceiling, and here the ceiling moves. Doom has the flag **Lower Unpegged** for this: it nails the texture to the floor. **Make Door** sets it. Our small engine doesn’t look at this flag. You know where to add it: in `wall.asm`.
- **A step can’t be climbed.** It is higher than 24, or there is less than 56 of room above it.

---

## Part 4: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Which wall do you see?

Room A: floor 0, ceiling 128. Room B: floor 24, ceiling 96. You stand in A. Which textures does the line need on your side, and how high is each piece? And on the side of B?

### 2. Steps without a tool

A floor is at 0, a balcony at 120. Which is the smallest number of steps between them? How high is each floor if all are the same? How long do the stairs get with 32 units per step?

### 3. Be the repair shop

Four complaints. What is the reason for each?

**a)** “I walk through my window.” **b)** “My door opens and goes up to the ceiling, and I still can’t walk through.” **c)** “There is a hole above my door.” **d)** “I see the sky below my stairs.”

### 4. A lamp in the ceiling

Draw a square from X = 672 to 800 and from Y = 128 to 256 in room 2. Ceiling 168, light 255, ceiling picture `OLGHTG12`. Which wall do you need for its edge?

### 5. A lift

Your engine knows the action 62. Turn the piece behind the stairs into a balcony with the height 96, and build a lift in front of it. Give the lift the tag 1, and the line in front of it action 62 and tag 1. How does the player come down again?

### 6. A secret door

Build a door that looks like the wall around it. Then give the player a fair hint: a texture that is a tiny bit different, or a light under it.

### 7. A corridor

Connect two rooms with a corridor that has a corner. The enemy at its end must not see the player before they come around it. Which function of your engine decides that?

### 8. For the game

Build the second and third room of your plan, with one door and one difference in height. Test after every room, not at the end. Then ask a friend to play, and **say nothing**. Write down where they look first and where they get lost.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 5: Review

1. What is a wall between two rooms made of?
2. Which three numbers make a sector a window?
3. What does the command Make Door change?
4. When does a line need a lower texture?
5. What does F4 do?
6. Why should you be near when you draw?
7. *Chapter 61:* Which three questions does your engine ask about a line with two sides?
8. *Chapter 62:* What does a tag do?
9. *Chapter 58:* Why can’t one room lie above another one in this format?

---

## Key Takeaways

1. A step is a sector that is a little higher.
2. Steps must not be too high for the player.
3. F4 finds mistakes that you do not see.
4. Missing textures show up from the lower side.

---

## Glossary

|                    |                                                     |
| ------------------ | --------------------------------------------------- |
| **one-sided line** | A wall with a room on one side only.                |
| **two-sided line** | A border between two sectors. You can look through. |
| **unpegged**       | A texture hangs on the other edge than usual.       |

---

## Additional Resources

- [Slides of this week](WEEK101-SLIDES.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 100](../WEEK100/WEEK100.md) | [All weeks](../README.md#syllabus) | [Week 102](../WEEK102/WEEK102.md)
