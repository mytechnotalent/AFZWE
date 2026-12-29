# Week 103: Light, the Exit and the Curve of a Level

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

- Place weapons, ammunition and health
- Place enemies so that a fight is fair
- Guide the player with light
- Build the exit

This week belongs to **Chapter 72: Items, an enemy, light and the exit** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 102

Last week was about *Items and Enemies: Placing Things and a Fair Fight*. You should be able to explain these sentences in your own words:

- Give the weapon before the enemy
- Count the shots that an enemy needs
- Leave a place to hide
- Let the player see danger before it begins

---

## Part 1: Light is a signpost

People walk to the light. That is older than all games. You can use it:

- Draw a square of 128 units into the middle of room 2. Ceiling 168 instead of 160, light 255, ceiling picture `OLGHTG12`, and `OBASEL22` as the upper texture around it.
- The rest of the room stays at 160.

Now there is a bright field on the floor, right between the door and the stairs. It says without words: **this way.** Dark corners say: something may be here.

The engine knows nothing about lamps. It only knows that this sector has the number 255. **You** have made a lamp from it.

---

## Part 2: The exit

Every level needs an end that you **want** to reach. Ours is a switch, high up at the end of the room. You see it as soon as the door opens, but the enemies are in between.

1. Press L. The wall at the end is one long line. We need a piece of 128 units in its middle. Press V, hold the mouse over the wall at Y = 128 and press the key **Ins**. Do the same at Y = 256. Two new corners split the line into three.
2. Right-click the middle piece. **Middle** texture: `OSWTCHE6`. **Action**: 11, “S1 Exit Level”.

![Figure](img/WEEK103-FIG01.png)

*The end of the level: one line with the action 11.*

![start](start.png)

![fight](fight.png)

*Left: you see the shotgun, the window and the door. Right: they have seen you. The window is red, because you have been hit.*

Press E in front of the switch, and “Level complete” appears. You have made a game!

---

## Part 3: The curve of a level

Good levels breathe. Tension goes up and down:

![Figure](img/WEEK103-FIG02.svg)

*Without the valleys, nobody would notice the mountains.*

Three old rules help:

- **Teach first.** Show a new enemy alone, before two of them come.
- **Reward the curious.** Somebody who looks behind the pillar should find something.
- **Never punish without a warning.** The player must be able to say “that was my mistake”.

> **Try it**
>
> 1. Turn both enemies to the east and sneak up to them.
> 2. Delete the shotgun and play again. Is it a different level?
> 3. Swap the light: room dark, stairs bright. Where do you walk now?

---

## Part 4: Common mistakes

- **The thing isn’t there.** Your engine doesn’t know its number, or the thing stands in a wall.
- **The enemy doesn’t move.** It sticks in a wall or in another thing. A soldier needs 40 units, a demon 60. F4 finds “stuck things”.
- **The exit doesn’t work.** The action is on the wrong line, or on a line with two sides that you don’t look at from its front.
- **It is much too hard.** You know your own level by heart. Everybody else doesn’t. Make it easier than you think.

---

## Part 5: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Which number?

Write down the numbers for: a shotgun, 25 health, a demon, a lamp, a soldier with a shotgun, the start. Then find in `thing.asm` how large each one is.

### 2. Is it fair?

A map has 4 soldiers, 3 imps and 2 demons. There are 50 bullets at the start, 3 clips, a shotgun and 2 times shells. Calculate both sides. What happens if the player doesn’t find the shotgun?

### 3. Why is it here?

Finish the sentence for each thing in our map: “It is here so that the player …” One of them could go without harm. Which one would you take out?

### 4. Be the repair shop

**a)** An imp stands 10 units from a wall and never comes. **b)** A player finds a medikit at the start, with full health. **c)** The exit is right behind the player at the start. **d)** Three demons wait behind the first door. Which of these are mistakes of technique, and which are mistakes of design? Repair all four.

### 5. An ambush, but a fair one

Build a place where an enemy waits around a corner. Give the player one hint before: a light, a window, a sound. Test it with somebody who doesn’t know the map.

### 6. A secret

Hide green armor behind a secret door. The hint must be visible, but not loud. How many of your friends find it?

### 7. Tell it without words

In three rooms, tell a story only with things, light and textures: somebody was here before you, and they fled. No text, no sound.

### 8. For the game

Fill your own map with things. First write the list with the column “Why there?”, and only then open UDB. Calculate if it is fair. Draw the curve of tension, and compare it with what a test player tells you.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 6: Review

1. What does your engine do with a thing that it doesn’t know?
2. Which action ends a level?
3. How do you calculate if a fight is fair?
4. How do you make a lamp?
5. Why does a level need quiet places?
6. Which angle must an enemy have to look to the west?
7. *Chapter 65:* In which two ways does an enemy notice you?
8. *Chapter 64:* How many bullets does the shotgun fire at once?
9. *Chapter 66:* What does armor do?

---

## Key Takeaways

1. Players walk towards the light.
2. An exit is an action on a line.
3. Quiet and loud parts take turns.
4. Watch somebody else play your map.

---

## Glossary

|                  |                                                              |
| ---------------- | ------------------------------------------------------------ |
| **level design** | The art of building places in which people like to play.     |
| **balance**      | The relation between what is asked of the player and what the player gets. |
| **pacing**       | The change between tension and rest.                         |
| **secret**       | A hidden place with a reward.                                |

---

## Additional Resources

- [Slides of this week](WEEK103-SLIDES.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 102](../WEEK102/WEEK102.md) | [All weeks](../README.md#syllabus) | [Week 104](../WEEK104/WEEK104.md)
