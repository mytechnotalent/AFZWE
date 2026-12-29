# Week 71: The 3D Engine: The Plan, Many Files and the First Window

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

- See the whole plan of a 3D engine on one page
- Split a program into several files that work together
- Write a script that builds everything with one command
- Open a window with the first part of your engine

This week belongs to **Chapter 50: The plan of the engine** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 70

Last week was about *Project: A 2D Game, Chips, Guards and the End*. You should be able to explain these sentences in your own words:

- Taking a chip changes the map
- Guards turn around at walls
- A game has states: begin, play, won, lost
- Small functions are easy to repair

---

Everything up to here was training. Now you build the machine: a real 3D engine. You will walk through rooms, open doors, ride on a lift and meet enemies. And the rooms come from a map that **you** draw in Ultimate Doom Builder.

![Figure](img/WEEK071-FIG01.png)

*This is the goal. Every wall, every number and every step in this picture is done by code that you will know.*

---

## Part 1: The plan

An engine sounds like magic. But look at what it really does in each picture:

![Figure](img/WEEK071-FIG02.svg)

*One turn of the loop. It happens 60 times in a second.*

1. **Read** the keys and the mouse.
2. **Move** the world by one small step: the player, the doors, the enemies.
3. **Draw** one picture of it: walls, floors, things, numbers.

That is the loop from chapter 49. It has not changed. Only the pieces inside are larger. So the engine is cut into 19 parts, and each part has one job. You will write them in this order:

| **Chapter** | **Part**                | **Job**                      | **Lines** |
| ----------- | ----------------------- | ---------------------------- | --------- |
| 50          | `screen.asm`            | the window and the time      | 135       |
| 51          | `angle.asm`             | sine, cosine and directions  | 165       |
| 52          | `vector.asm`            | arrows made of numbers       | 77        |
| 53          | `view.asm`              | from the world to the screen | 445       |
| 54          | `wad.asm`               | reads WAD files              | 239       |
| 55          | `map.asm`               | reads the lists of a map     | 415       |
| 56          | `picture.asm`           | colors and pictures          | 661       |
| 57          | `wall.asm`              | draws walls                  | 509       |
| 58          | `floor.asm`             | cuts and draws floors        | 668       |
| 59          | `light.asm`             | light and distance           | 99        |
| 60          | `player.asm`            | looking and walking          | 278       |
| 61          | `solid.asm`             | walls that stop you          | 400       |
| 62          | `trace.asm`, `door.asm` | rays, doors and lifts        | 212, 583  |
| 63          | `thing.asm`             | pictures that face you       | 651       |
| 64          | `weapon.asm`            | shooting                     | 723       |
| 65          | `enemy.asm`             | looking, hunting, fighting   | 530       |
| 66          | `health.asm`            | items, numbers and rules     | 751       |
| 67          | `sound.asm`             | sounds and music             | 261       |

Together that is 7802 lines. More than a quarter of them hold no instruction at all, only comments or nothing. Nobody writes this in one day. **But you never need to think about all of it at once.** After every chapter you have a program that runs, and you can look at what is new.

There is one iron rule in this list: **a part may only use parts that stand above it.** So `wall.asm` may ask `picture.asm` for something, but never the other way around. That is why you can build and test after each chapter, although the rest doesn’t exist yet. Programmers call this layers.

---

## Part 2: What is not in the engine

Look at the list again. There is no word about a room, a color of a wall, or the place of an enemy. This is on purpose. **The engine is a machine that plays maps. It knows nothing about any one map.** If you want another level, you change the WAD file and not one line of assembler. FighterVex is built in the same way.

What do we get from others? Let us be honest about it:

| **From where**  | **What**                                                     |
| --------------- | ------------------------------------------------------------ |
| raylib          | Opens the window, reads keys and mouse, talks to the graphics card and the sound card. You know it from chapter 47. |
| `freedoom2.wad` | Pictures of things, enemies and weapons, colors, letters and sounds. Many people made it, and everybody may use it. |
| `otex.wad`      | Pictures for walls and floors, by Ola Björling (ukiro).      |
| you             | Everything else: all the thinking.                           |

The three WAD files lie in the folder `wads`. The third one, `book.wad`, is the small test map of this book.

---

## Part 3: Many files, one program

Until now, each of your programs was **one** file. With 7802 lines that would be no fun: you would search for hours. So every part gets its own file. NASM translates each one alone, and the linker puts them together. You saw in chapter 46 how it does that: every file has holes, and the linker fills them.

You need only two words, and you know both:

|               |                                                              |
| ------------- | ------------------------------------------------------------ |
| `global Sine` | **in the file that has the function:** “Others may use this name.” |
| `extern Sine` | **in the file that wants it:** “This name comes from somewhere else.” |

![Figure](img/WEEK071-FIG03.svg)

*Each side says one half of the sentence. The linker joins them.*

This works not only for functions but also for data. `Step`, the time of the last picture, is a float in `screen.asm`. All parts may read it.

> **Stop and predict**
>
> You forget `global Sine` in `angle.asm`. Who complains: NASM or the linker? And what happens if you forget `extern Sine` in `circle.asm`?

If `global` is missing, NASM is happy with both files, because it only sees one at a time. **The linker** complains: “undefined reference to `Sine`”. If `extern` is missing, **NASM** complains at once: `` symbol `Sine' not defined ``. So the message tells you which file you must open.

### One file for all names

Some things are needed in every file: the size of the window, the colors, and the structs from chapter 36. Would you type them 19 times? Then one day you change one of them and forget another. Instead they all stand in one file, `engine.inc`, and each part begins with this line:

**`WEEK071/empty.asm`**

```nasm
%include "engine.inc"                                           ; names and structs of the engine
```

`%include` is a command for NASM, not for the processor. It means: **put the text of that file here, as if I had typed it.** An include file makes no bytes by itself. It only holds names. Here is its beginning, all numbers with a name:

**`engine/engine.inc`**

```nasm
WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
BLACK                         equ 0xFF000000                    ; color of an empty window
GREEN                         equ 0xFF88FF39                    ; bright green
WHITE                         equ 0xFFEEF0EB                    ; nearly white
RED                           equ 0xFF3C28E6                    ; warning red
GRAY                          equ 0xFF5A5446                    ; dark gray
MOST_CORNERS                  equ 40                            ; corners of the largest shape
LINE_BLOCKS                   equ 1                             ; flag: nobody walks through
LINE_TOP_FREE                 equ 8                             ; flag: upper picture hangs down
LINE_LOW_FREE                 equ 16                            ; flag: lower picture is free
SOLID                         equ 1                             ; flag: this thing is in the way
ITEM                          equ 2                             ; flag: the player can take it
ENEMY                         equ 4                             ; flag: it thinks and fights
```

Don’t learn this by heart. You will meet each name where it is needed, and then we look at the rest of the file, too.

---

## Part 4: One command for everything

To build a program with 19 parts you would have to type 20 commands with `nasm` and a very long one with `gcc`. After the third time you make a mistake. So let the computer do it. A script is a text file with commands, and the computer runs them from top to bottom.

```nasm
param([Parameter(Mandatory)][string]$Name)

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# Folders of the engine and of its finished parts
$Engine = $PSScriptRoot
$Parts = "$Engine\parts"

# Stop if the last program failed
function Assert-Success([string]$Step) {
    if ($LASTEXITCODE) { throw "$Step failed" }
}

# Assemble all parts of the engine
$null = New-Item -ItemType Directory -Force $Parts
foreach ($File in Get-ChildItem "$Engine\*.asm") {
    nasm -f win64 "-I$Engine/" $File.FullName -o "$Parts\$($File.BaseName).obj"
    Assert-Success $File.Name
}

# Assemble the program
nasm -f win64 "-I$Engine/" "$Name.asm" -o "$Name.obj"
Assert-Success "$Name.asm"

# Link everything
gcc "$Name.obj" (Get-ChildItem "$Parts\*.obj").FullName -o "$Name.exe" "-L$Engine\..\lib" -lraylib -lopengl32 -lgdi32 -lwinmm
Assert-Success "Linking"
Write-Host "Built: $Name.exe"
```

You can read it nearly without help:

- `param(...)` takes the word that you type behind the name of the script.
- `$Engine` is a variable. `$PSScriptRoot` is the folder in which the script lies.
- `foreach` is a loop over all files that end with `.asm`.
- `-I` tells NASM in which folder it finds `engine.inc`. The slash at the end must be there.
- `$LASTEXITCODE` is the number that the last program gave back. **It is the number from `eax` at the end of `main`.** That is why all your programs end with 0 if all is well.

Windows protects you from strange scripts, so at first it runs none. Allow your own ones with this command. You need it only once:

```powershell
PS> Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

If you downloaded the script and didn’t type it yourself, Windows still stops it. First read it. Then say `Unblock-File ..\engine\build.ps1`.

Now one short command builds a program of a lesson. You must be in the folder of the lesson:

**`WEEK071/empty.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawText                                                 ; draws text
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My engine", 0                                      ; title of the window
Hello:
  db        "Here will be a world", 0                           ; text in the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens a window with the engine and writes a line.
;
; @details Four calls are enough for the whole life of a window.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  lea       rcx, [Hello]                                        ; load address of the text
  mov       edx, 190                                            ; load X
  mov       r8d, 190                                            ; load Y
  mov       r9d, 24                                             ; load the size
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawText                                            ; draw the text
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 empty
Built: empty.exe
PS> .\empty.exe
```

![empty](empty.png)

*A black window with a promise.*

> **Watch out**
>
> The script begins with a header made of comments. Keep it. In half a year you will not remember what the file is for. The header does.

---

## Part 5: The first part: screen.asm

It has four functions. A program with a window has always the same life, and each function is one step of it:

| **Function**   | **When**                                                     |
| -------------- | ------------------------------------------------------------ |
| `Open_Screen`  | once, at the beginning                                       |
| `Next_Picture` | at the start of each picture; it gives 0 if the window should close |
| `Show_Picture` | at the end of each picture                                   |
| `Close_Screen` | once, at the end                                             |

`Next_Picture` does the most. It asks if the window should close, measures the time, and makes everything black. Look at the line with `minss`. It takes the **smaller** one of two floats. So a step is never longer than 0.05 seconds, even if the computer was busy. You know why from chapter 49: otherwise the player could jump through a wall.

**`engine/screen.asm`**

```nasm
  call      GetFrameTime                                        ; how long was the last picture?
  minss     xmm0, [Longest]                                     ; never more than the longest step
  movss     [Step], xmm0                                        ; keep it for everybody
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, BLACK                                          ; load the color
  call      ClearBackground                                     ; fill the window
```

Why do we write functions that only call other functions? Because every program needs these lines, and now it needs one `call` for them. And if you want a larger window one day, there is exactly one place to change.

---

## Part 6: The code of this lesson

Make a new folder `engine` beside your lessons. Put `engine.inc`, the build script and this file into it. The next chapters add one or two files each. (If you use the finished folder from the book, all parts are there already. That does no harm.)

**`engine/screen.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern EndDrawing                                               ; shows the finished picture
extern GetFrameTime                                             ; gives the time of one picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global Step                                                     ; seconds since the last picture
global Sounds_Wanted                                            ; sounds that somebody asked for
global Open_Screen                                              ; opens the window
global Next_Picture                                             ; begins the next picture
global Show_Picture                                             ; shows the finished picture
global Close_Screen                                             ; closes the window

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Longest:
  dd        0.05                                                ; longest step in seconds

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Step:
  resd      1                                                   ; one float
Sounds_Wanted:
  resd      1                                                   ; one bit for each sound

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens the window.
;
; @details The size is in engine.inc. Everything else opens later.
;
; @param   rcx  title of the window
; @retval  None
;
Open_Screen:
.Open_Screen_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r8, rcx                                             ; the title is the third value
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
.Open_Screen_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Begins the next picture.
;
; @details It also measures the time. A long break counts only a little.
;
; @param   None
; @retval  eax  1 to go on, 0 if the window closes
;
Next_Picture:
.Next_Picture_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .Next_Picture_End                                   ; branch if it should
  call      GetFrameTime                                        ; how long was the last picture?
  minss     xmm0, [Longest]                                     ; never more than the longest step
  movss     [Step], xmm0                                        ; keep it for everybody
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, BLACK                                          ; load the color
  call      ClearBackground                                     ; fill the window
  mov       eax, 1                                              ; yes, go on
  jmp       .Next_Picture_Pop_Registers                         ; done
.Next_Picture_End:
  xor       eax, eax                                            ; no, this is the end
.Next_Picture_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shows the finished picture.
;
; @details It waits until the next one may begin.
;
; @param   None
; @retval  None
;
Show_Picture:
.Show_Picture_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      EndDrawing                                          ; show the picture and wait
.Show_Picture_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Closes the window.
;
; @details The system gets everything back.
;
; @param   None
; @retval  None
;
Close_Screen:
.Close_Screen_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      CloseWindow                                         ; close the window
.Close_Screen_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller
```

And this is the program that uses it. See how short it is:

**`WEEK071/empty.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawText                                                 ; draws text
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My engine", 0                                      ; title of the window
Hello:
  db        "Here will be a world", 0                           ; text in the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens a window with the engine and writes a line.
;
; @details Four calls are enough for the whole life of a window.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  lea       rcx, [Hello]                                        ; load address of the text
  mov       edx, 190                                            ; load X
  mov       r8d, 190                                            ; load Y
  mov       r9d, 24                                             ; load the size
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawText                                            ; draw the text
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Change the size of the window in `engine.inc` to 960 × 600. How many files do you have to change?
> 2. Remove the line `extern Open_Screen` from `empty.asm`. Who complains, and with which words? Put it back.
> 3. Write `call Open_Scren` and `extern Open_Scren`. Who complains now?

---

## Part 7: Common mistakes

- **`undefined reference to ...`** comes from the linker. The name isn’t `global` anywhere, or you wrote it in two different ways. Large and small letters count.
- **`symbol ... not defined`** comes from NASM. The `extern` is missing.
- **`unable to open include file`**: NASM doesn’t find `engine.inc`. The `-I` is missing, or its slash at the end.
- **A value in a register is lost.** A function in another file follows the same rules as `printf`. It may change `rax`, `rcx`, `rdx` and `r8` to `r11`.
- **Two files have the same `global` name.** The linker says “multiple definition”. Labels that begin with a point can’t collide.

See every line of the programs of this chapter at work in [WEEK071a.md](WEEK071a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Who complains?

Write N for NASM, L for the linker, or R if the mistake only shows when the program runs.

\_\_\_\_\_\_\_\_ `extern Sine` is missing in the file that uses it

\_\_\_\_\_\_\_\_ `global Sine` is missing in `angle.asm`

\_\_\_\_\_\_\_\_ `mov eax, [Stepp]` with `extern Stepp`

\_\_\_\_\_\_\_\_ `moov eax, 1`

\_\_\_\_\_\_\_\_ `Next_Picture` is never called

\_\_\_\_\_\_\_\_ two parts have a `global Draw`

### 2. Layers

Look at the table with the parts. Which of these calls are allowed? **a)** `wall.asm` calls `Get_Wall` in `picture.asm`. **b)** `map.asm` calls `Draw_Walls` in `wall.asm`. **c)** `enemy.asm` calls `Move_Body` in `solid.asm`. **d)** `solid.asm` calls `Hurt_Player` in `enemy.asm`.

### 3. Put it in order

This is the life of a window. Write the numbers 1 to 5 in front of the lines.

```nasm
[  ]  jz        .main_Close
[  ]  call      Next_Picture
[  ]  call      Open_Screen
[  ]  lea       rcx, [Hello]
[  ]  test      eax, eax
```

(The line with `lea` is where the drawing begins.)

### 4. A clock

Write `clock.asm`. It shows how many seconds the program has been running. Add `Step` to a float in each picture. Use `cvttss2si` and `sprintf`.

### 5. Be the repair shop

In `broken.asm` the text `>>>` should run to the right. It doesn’t. The place is in `r10d`. Which rule from chapter 27 is broken here? Repair it in **two** different ways.

### 6. A slower world

Change `clock.asm` so that everything happens at half speed, and call it `slow.asm`. There is one line in `screen.asm` where this works for **every** program at once. Which one? What would you have to do without this one place?

### 7. Pictures as bars

Write `bars.asm`. For each picture it draws a green bar, and its height shows how long the picture took: 6000 pixels for one second, so 100 pixels for a 60th. Keep the last 160 times in an array. Are the bars equally high on your computer?

![bars](bars.png)

*160 pictures, all equally long. (This picture comes from a test. On a real computer the bars shake a little.)*

### 8. For the game

Take a sheet of paper and cut **your own** idea for a game into parts, like the table above. Each part gets a name, one job in one sentence, and a list of the parts that it may use. No part may use a part below it. Between 6 and 12 parts are good.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. What does `global` say, and what does `extern` say?
2. Which program fills the holes between the files?
3. What does `%include` do?
4. Why may a part only use parts above it?
5. Why does `Next_Picture` limit the time of a step?
6. What are the three steps in each turn of the loop?
7. *Chapter 27:* Which registers keep their value over a `call`?
8. *Chapter 46:* What is a relocation?
9. *Chapter 48:* What do you multiply a speed with?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK071`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK071
```

| Program | What it does |
| --- | --- |
| [bars.asm](bars.asm) | Solution: draws the times of the last 160 pictures as bars. *(solution of an exercise)* |
| [broken.asm](broken.asm) | A program with a mistake: the text doesn't move as it should. |
| [clock.asm](clock.asm) | Solution: shows how long the program runs. *(solution of an exercise)* |
| [empty.asm](empty.asm) | The smallest program with our engine. |
| [fixed.asm](fixed.asm) | Solution: the place is in a register that calls don't change. *(solution of an exercise)* |
| [slow.asm](slow.asm) | A clock that runs at half speed. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 bars
PS> .\bars.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK071a.md](WEEK071a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [50-engine.pdf](../textbook/steps/50-engine.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. An engine knows no story, no map and no monster by name.
2. global offers a name, `extern` asks for one.
3. One file for one job.
4. A script never forgets a step.
5. Begin with the part that shows something.

---

## Glossary

|                  |                                                     |
| ---------------- | --------------------------------------------------- |
| **engine**       | The part of a game that works for every level.      |
| **layer**        | Parts that only use the parts below or before them. |
| **include file** | A text with names that is put into many files.      |
| **script**       | A text file with commands for the computer.         |

---

## Additional Resources

- [Slides of this week](WEEK071-SLIDES.pdf)
- [Every step in GDB](WEEK071a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/50-engine.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 70](../WEEK070/WEEK070.md) | [All weeks](../README.md#syllabus) | [Week 72](../WEEK072/WEEK072.md)
