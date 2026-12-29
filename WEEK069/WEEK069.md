# Week 69: Project: A 2D Game, the Map and the Walls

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

- Build a complete game out of small functions
- Make a map from letters
- Stop the player at walls, and let them slide along
- Let guards walk, and end the game in the right way

This week belongs to **Chapter 49: Project: a 2D game** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 68

Last week was about *Time, Keys and Movement: The Same Speed on Every Computer*. You should be able to explain these sentences in your own words:

- Never move by a fixed step per frame
- way = speed times time of the frame
- Held down and just pressed are two questions
- A timer counts down with the frame time
- Gravity changes the speed, the speed changes the place

---

You have all the parts: loops, arrays, structs, text, floats, keys and pixels. Now you put them together. The game is called *Data Run*. You are the green box in a computer center. Collect all gold chips. The red guards must not catch you. When the last chip is yours, the exit turns white. You have three lives.

![clock](clock.png)

![game](game.png)

*In the middle of the game, and a win. (On the left with a time bar, that is one of your tasks.)*

It has fewer than 800 lines, and many of them are only comments. You build it piece by piece now. The complete source code comes at the end, and then you start it.

---

## Part 1: First a plan

Never begin a big program with typing. Write down what it must do, and cut it into pieces that you can test one by one:

| **Step** | **What works after it**              | **File**   |
| -------- | ------------------------------------ | ---------- |
| 1        | The map is drawn.                    | `map.asm`  |
| 2        | The player walks and stops at walls. | `walk.asm` |
| 3        | Chips, points, exit                  | `game.asm` |
| 4        | Guards and lives                     | `game.asm` |
| 5        | Beginning and end                    | `game.asm` |

After each step you have a program that runs. If something breaks, the mistake is in the last few lines.

---

## Part 2: Step 1: a map of letters

The map is text. You can read it, and you can change it in the editor. Each letter is one tile, a square with 32 × 32 pixels:

**`WEEK069/game.asm`**

```nasm
Level:
  db        "####################"                              ; row 0
  db        "#P..#....o...#....o#"                              ; row 1
  db        "#.#.#.####.#.#.##.##"                              ; row 2
  db        "#.#...#o...#...#...#"                              ; row 3
  db        "#.#####.##.#####.#.#"                              ; row 4
  db        "#...h.........h..#o#"                              ; row 5
  db        "#.###.####.###.##..#"                              ; row 6
  db        "#o#...#...v#...#...#"                              ; row 7
  db        "###.#.#.##.#.#.#.#.#"                              ; row 8
  db        "#...#o..#o...#...#E#"                              ; row 9
  db        "####################"                              ; row 10
Looks:
```

| **Letter** | **Meaning** | **Letter** | **Meaning**                              |
| ---------- | ----------- | ---------- | ---------------------------------------- |
| `#`        | wall        | `P`        | the player begins here                   |
| `.`        | empty       | `h`        | a guard that walks to the left and right |
| `o`        | chip        | `v`        | a guard that walks up and down           |
| `E`        | exit        |            |                                          |

How does a letter look? This is data, too. A table holds the letter, the gap at each side and the color:

**`WEEK069/map.asm`**

```nasm
Looks:
  dd        '#', 1, GRAY                                        ; wall
  dd        'o', 12, GOLD                                       ; chip with data
  dd        'E', 4, DARK                                        ; exit, closed
  dd        'O', 4, WHITE                                       ; exit, open
Looks_End:
```

`Draw_Tile` searches the letter in this table. If it isn’t there, nothing is drawn. From the number of the tile it gets row and column with one division, and multiplied by 32 they are pixels:

**`WEEK069/map.asm`**

```nasm
.Draw_Tile_Found:
  mov       r10d, [r11+Look.gap]                                ; load the gap
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, COLUMNS                                        ; load the tiles of a row
  div       ecx                                                 ; eax is the row, edx the column
  imul      edx, edx, TILE                                      ; column in pixels
  add       edx, r10d                                           ; and the gap
  imul      eax, eax, TILE                                      ; row in pixels
  lea       eax, [rax+r10+TOP]                                  ; the gap, and the lines above
  mov       ecx, edx                                            ; load the left edge
  mov       edx, eax                                            ; load the top edge
  mov       r8d, TILE                                           ; load the size of a tile
  sub       r8d, r10d                                           ; without the gap on the left
  sub       r8d, r10d                                           ; without the gap on the right
  mov       r9d, r8d                                            ; the height is the same
  mov       eax, [r11+Look.color]                               ; load the color
  mov       [rsp+32], eax                                       ; it is place 5
  call      DrawRectangle                                       ; draw the tile
.Draw_Tile_Pop_Registers:
```

![map](map.png)

*Step 1 is done.*

---

## Part 3: Step 2: walls that stop you

The player is a box with 22 × 22 pixels at any place, not only on whole tiles. Its place is a pair of floats. To find out which tile lies below a point, you divide by 32. That is a shift by 5 bits:

**`WEEK069/walk.asm`**

```nasm
Find_Tile:
.Find_Tile_Calculate:
  shr       ecx, 5                                              ; column in tiles
  shr       edx, 5                                              ; row in tiles
  imul      edx, edx, COLUMNS                                   ; tiles in all rows above
  add       edx, ecx                                            ; add the column
  lea       rax, [Map]                                          ; load address of the map
  add       rax, rdx                                            ; address of the letter
  ret                                                           ; return to caller
```

May the player stand somewhere? Look at the **four corners** of the box. If one of them is in a wall, the answer is no. A small trick saves work: the corners have the numbers 0 to 3. Bit 0 says “right”, bit 1 says “below”.

**`WEEK069/walk.asm`**

```nasm
.Is_Free_Next:
  cvttss2si ecx, [rbx]                                          ; load the column
  cvttss2si edx, [rbx+4]                                        ; load the row
  test      r12d, 1                                             ; is it a corner on the right?
  jz        .Is_Free_Row                                        ; no, go on
  add       ecx, SIZE-1                                         ; yes, go to the right edge
.Is_Free_Row:
  test      r12d, 2                                             ; is it a lower corner?
  jz        .Is_Free_Look                                       ; no, go on
  add       edx, SIZE-1                                         ; yes, go to the lower edge
.Is_Free_Look:
  call      Find_Tile                                           ; which letter is there?
  cmp       byte [rax], '#'                                     ; is it a wall?
  je        .Is_Free_Wall                                       ; yes, the place is not free
  inc       r12d                                                ; go to the next corner
  cmp       r12d, 4                                             ; compare with the count
  jl        .Is_Free_Next                                       ; repeat for all corners
  mov       eax, 1                                              ; all corners are free
  jmp       .Is_Free_Pop_Registers                              ; done
.Is_Free_Wall:
```

> **Stop and predict**
>
> The box is 22 pixels wide, a tile is 32. Why are four corners enough? What could go wrong with a box of 40 pixels?

A box that is larger than a tile could have a wall between its corners, and nobody would notice. Our box is smaller, so all is well.

Now moving. **Try it, look, and go back if it was wrong:**

**`WEEK069/walk.asm`**

```nasm
  movss     xmm0, [Step]                                        ; load the step
  addss     xmm0, [rbx]                                         ; add it
  movss     [rbx], xmm0                                         ; try the new place
  call      Is_Free                                             ; is there room?
  cmp       eax, 0                                              ; is the answer no?
  jne       .Try_Move_Pop_Registers                             ; there is room, stay here
  mov       [rbx], r12d                                         ; go back
.Try_Move_Pop_Registers:
```

`Move_Player` calls this twice, once for the side and once for up and down. This is important. If you hold two keys and one way is blocked, the other one still works. **The player slides along the wall** and doesn’t stick to it. Every good 3D game does the same. You will meet this again in chapter 61.

### Not too far at once

If the computer is busy for a moment, a frame can take half a second. In this time the player would move 60 pixels in one jump, over a wall and out of the map. That is why `Read_Time` never allows more than 0.05 seconds. The game is slower for this moment, but it stays right.

**`WEEK069/walk.asm`**

```nasm
  call      GetFrameTime                                        ; seconds since the last picture
  minss     xmm0, [Time_Most]                                   ; never more than this
  movss     [Time], xmm0                                        ; keep it for all steps
```

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK069`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK069
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [clock.asm](clock.asm) | Solution: Data Run with a time limit. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [game.asm](game.asm) | Data Run: get all the chips and leave. Letters make the map. The player collects the chips, avoids the guards and leaves through the exit. |
| [gold.asm](gold.asm) | The game with a second kind of chip that gives 50 points. Letters make the map. The player collects the chips, avoids the guards and leaves through the exit. *(solution of an exercise)* |
| [hunt.asm](hunt.asm) | The game with a guard that follows the player. Letters make the map. The player collects the chips, avoids the guards and leaves through the exit. *(solution of an exercise)* |
| [key.asm](key.asm) | Solution: Data Run with a locked door and its key. *(solution of an exercise)* |
| [map.asm](map.asm) | Draws the map of the game from letters. |
| [record.asm](record.asm) | The game keeps the best score in a file. Letters make the map. The player collects the chips, avoids the guards and leaves through the exit. *(solution of an exercise)* |
| [walk.asm](walk.asm) | The player walks and can't go through walls. |

A program with a window needs the library raylib, too:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK069a.md](WEEK069a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [49-game2d.pdf](../textbook/steps/49-game2d.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A letter in the map is a tile in the world.
2. Test each direction alone, and the player slides along walls.
3. Ask the map before you move.
4. Every step ends with a game that runs.

---

## Additional Resources

- [Slides of this week](WEEK069-SLIDES.pdf)
- [Every step in GDB](WEEK069a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/49-game2d.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 68](../WEEK068/WEEK068.md) | [All weeks](../README.md#syllabus) | [Week 70](../WEEK070/WEEK070.md)
