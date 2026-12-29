# Week 102: Items and Enemies: Placing Things and a Fair Fight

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

- Place weapons, ammunition and health
- Place enemies so that a fight is fair
- Guide the player with light
- Build the exit

This week belongs to **Chapter 72: Items, an enemy, light and the exit** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 101

Last week was about *A Second Room: Stairs and Finding What You Forget*. You should be able to explain these sentences in your own words:

- A step is a sector that is a little higher
- Steps must not be too high for the player
- F4 finds mistakes that you do not see
- Missing textures show up from the lower side

---

Your map has rooms, but nothing to do. Now come the things that make a player’s heart beat. The technique is easy, all of it is a right click in the mode for things. **The hard part is to decide.** So this chapter is about both.

---

## Part 1: The things that your engine knows

UDB offers more than a hundred things. Your engine has a table with thirteen kinds (chapter 63). It silently ignores all others:

| **Number** | **Name in UDB**   | **What it does in your engine**        |
| ---------- | ----------------- | -------------------------------------- |
| 1          | Player 1 start    | here you begin                         |
| 3004       | Former Human      | 20 health, shoots from far             |
| 9          | Former Sergeant   | 30 health, shoots harder               |
| 3001       | Imp               | 60 health, comes and bites             |
| 3002       | Demon             | 150 health, bites hard                 |
| 2001       | Shotgun           | the weapon and 8 shells                |
| 2007       | Ammo clip         | 10 bullets                             |
| 2008       | Shotgun shells    | 4 shells                               |
| 2011, 2012 | Stimpack, Medikit | 10 and 25 health                       |
| 2014       | Health bonus      | 1 health                               |
| 2018       | Green armor       | 100 armor                              |
| 2028       | Lamp              | stands in the way                      |
| 2035       | Barrel            | stands in the way, doesn’t explode yet |

If you don’t find a thing in the list, type its number into the field **Type**.

---

## Part 2: Our map

![Figure](img/WEEK102-FIG01.png)

*All things of the finished map. The arrow of an enemy shows where it looks.*

![Figure](img/WEEK102-FIG02.png)

*The same map after pressing W. The camera stands outside and looks in: a doll house.*

| **Thing**    | **X, Y**              | **Why there?**                                        |
| ------------ | --------------------- | ----------------------------------------------------- |
| Shotgun      | 416, 320              | You see it from the start. It pulls you to the door.  |
| Shells       | 416, 256              | On the way from the shotgun to the door.              |
| Lamps        | 64, 64 and 64, 320    | They make the corners behind you interesting.         |
| Medikit      | 608, 64               | In the corner right behind the door: a place to rest. |
| Barrels      | 608, 320 and 640, 320 | Something to hide behind.                             |
| Former Human | 992, 64               | Up on the stairs, looks at you, angle 180.            |
| Imp          | 992, 320              | Beside it. It comes down, so you must move.           |

Nothing on this list is there by chance. **Before you put down a thing, finish this sentence: “It is here so that the player …”** If you can’t, leave it out.

> **Stop and predict**
>
> You open the door and stand in the middle of it. Both enemies look to the west. Will they see you? Which angle would you give them if the player should be able to sneak in?

They look right at you, and both see you at once. With angle 0 they look to the east, at the wall. Then you can come close, until you make a noise.

---

## Part 3: Is the fight fair?

You can calculate that! Add up the health of all enemies, and compare it with everything that you can shoot:

| **What**                        | **Calculation** | **Points** |
| ------------------------------- | --------------- | ---------- |
| soldier and imp                 | 20 + 60         | 80         |
| pistol, 50 bullets at the start | 50 × 9          | 450        |
| shotgun with 8 shells           | 8 × 7 × 8       | 448        |
| 4 shells                        | 4 × 7 × 8       | 224        |

That is 1,122 points against 80. Even if only every fifth bullet hits, it is enough. A first level may be easy. Rule of thumb: **two to three times as much ammunition as needed** feels tense, less feels unfair. In the next chapter a program does this for you.

And your health? A soldier takes 9 at a time. The medikit behind the door gives back almost three hits.

---

## Key Takeaways

1. Give the weapon before the enemy.
2. Count the shots that an enemy needs.
3. Leave a place to hide.
4. Let the player see danger before it begins.

---

## Additional Resources

- [Slides of this week](WEEK102-SLIDES.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 101](../WEEK101/WEEK101.md) | [All weeks](../README.md#syllabus) | [Week 103](../WEEK103/WEEK103.md)
