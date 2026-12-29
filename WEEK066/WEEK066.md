# Week 66: A Window with raylib: Frames, Pixels and Coordinates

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

- Open a window of your own
- Say what happens sixty times per second
- Mix any color out of three bytes
- Draw a picture from a list in memory

This week belongs to **Chapter 47: A window with raylib** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 65

Last week was about *Inside a Program File: The PE Format and the Linker*. You should be able to explain these sentences in your own words:

- An object file has holes that the linker fills
- A Windows program begins with MZ
- The header lists all sections
- Windows maps the file into memory and starts it at the entry point
- Code is data that may be executed

---

Until now your programs lived in the terminal. It took your letters and drew them. Now you do its work yourself: **every single pixel of the window belongs to you.** From here on it goes straight to the game.

---

## Part 1: What a window is

A pixel is one point of the screen. Your screen has millions of them. A window is a rectangle of pixels that the system has given to your program. Windows, buttons and letters: all of it is only pixels with colors.

![Figure](img/WEEK066-FIG01.svg)

*The way from your program to the screen.*

The system opens the window and reports each key and each move of the mouse. The graphics card draws. To talk to both of them directly, you would need several hundred lines, with functions such as `CreateWindowExA` and `PeekMessageA`, and they would be different on every system. raylib is a free library that does this for us. It draws nothing on its own. We say what, where and in which color.

---

## Part 2: Getting raylib

The finished library lies in the folder `lib` of this book and has the name `libraylib.a`. Copy the folder `lib` so that it stands **next to** the folder in which you work. You can also find raylib at `raylib.com`. It is free for everybody.

The second command is longer from now on:

**`WEEK066/window.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawText                                                 ; draws text
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My first window", 0                                ; title of the window
Text:
  db        "Hello, window", 0                                  ; text in the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a window until somebody closes it.
;
; @details Each round of the loop draws one picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  lea       r8, [Title]                                         ; load address of the title
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
.main_Next:
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, NIGHT                                          ; load the color
  call      ClearBackground                                     ; fill the window
  lea       rcx, [Text]                                         ; load address of the text
  mov       edx, 180                                            ; column
  mov       r8d, 180                                            ; row
  mov       r9d, 40                                             ; size of the letters
  mov       dword [rsp+32], GREEN                               ; color
  call      DrawText                                            ; draw the text
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 window.asm
PS> gcc window.obj -o window.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> .\window.exe
```

| **Part**             | **What it tells the linker**                                 |
| -------------------- | ------------------------------------------------------------ |
| `-L..\lib`           | Look for libraries in the folder `lib`. Two points mean: one folder up. |
| `-lraylib`           | Take what we need from `libraylib.a`. The word `lib` at the front and the ending are left out. |
| `-lopengl32`         | The part of Windows that talks to the graphics card.         |
| `-lgdi32`, `-lwinmm` | Windows and pixels, and an exact clock.                      |

---

## Part 3: The first window

![window](window.png)

*The program `window`. The size is 640 × 400 pixels.*

**`WEEK066/window.asm`**

```nasm
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  lea       r8, [Title]                                         ; load address of the title
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
```

`InitWindow` gets the width, the height and the title. Then comes the heart of every game, a loop:

**`WEEK066/window.asm`**

```nasm
.main_Next:
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, NIGHT                                          ; load the color
  call      ClearBackground                                     ; fill the window
  lea       rcx, [Text]                                         ; load address of the text
  mov       edx, 180                                            ; column
  mov       r8d, 180                                            ; row
  mov       r9d, 40                                             ; size of the letters
  mov       dword [rsp+32], GREEN                               ; color
  call      DrawText                                            ; draw the text
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
```

> **Stop and predict**
>
> Where does the program wait for the user? And how often does it draw the text if you look at the window for ten seconds?

It never waits for a key. **It draws the whole picture again, sixty times per second**, whether something has changed or not. One round of this loop is called a frame. In ten seconds the text is drawn 600 times. This sounds like waste, but it makes everything simple. If something moves, you just draw it at another place in the next frame.

1. `WindowShouldClose` asks if somebody pressed Esc or closed the window. The answer is only in `al`, so we test only `al`.
2. `BeginDrawing` begins a new picture.
3. `ClearBackground` fills everything with one color. Otherwise the old picture would still be there.
4. Then you draw.
5. `EndDrawing` shows the picture, and waits until a sixtieth of a second is over.

### Two pictures

While you draw, nobody should see the half finished picture. That is why there are two buffers. You always draw into the one that is **not** shown. `EndDrawing` changes their roles. This is called double buffering. You have already done something similar in chapter 37, when you built a picture in memory and wrote it out all at once.

---

## Part 4: Where is a pixel?

The place (0, 0) is the **upper left** corner. The first number, x, goes to the right. The second one, y, goes **down**. In math at school y goes up. On screens it goes down, because old screens drew their lines from top to bottom, like you read a page.

![Figure](img/WEEK066-FIG02.svg)

*The place of a box is its upper left corner.*

A box needs five numbers: left edge, top edge, width, height and color.

**`WEEK066/order.asm`**

```nasm
  mov       ecx, 270                                            ; left edge
  mov       edx, 150                                            ; top edge
  mov       r8d, 100                                            ; width
  mov       r9d, 100                                            ; height
  mov       dword [rsp+32], GREEN                               ; color
  call      DrawRectangle                                       ; draw the box
```

Five parameters! Four go into registers. The fifth one goes to the stack, at `rsp+32`, directly above the 32 bytes that belong to the called function. You know this from chapter 27, and from now on you need it all the time. That is why `main` reserves 48 bytes and more.

---

## Part 5: The Programs of This Week

All programs of this chapter lie in the folder `WEEK066`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK066
```

| Program | What it does |
| --- | --- |
| [board.asm](board.asm) | Draws a chessboard with two loops. |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [colors.asm](colors.asm) | Mixes colors out of red, green and blue. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [flag.asm](flag.asm) | Solution: a flag with three stripes. *(solution of an exercise)* |
| [house.asm](house.asm) | Draws a house out of simple shapes. |
| [hud.asm](hud.asm) | Solution: a bar that shows the health. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. |
| [robot.asm](robot.asm) | Draws a picture from a list of boxes. |
| [stairs.asm](stairs.asm) | Solution: stairs with eight steps. *(solution of an exercise)* |
| [target.asm](target.asm) | Solution: a target with five rings. *(solution of an exercise)* |
| [window.asm](window.asm) | Opens a window and writes a text into it. |

A program with a window needs the library raylib, too:

```powershell
PS> nasm -f win64 board.asm
PS> gcc board.obj -o board.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> .\board.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK066a.md](WEEK066a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [47-window.pdf](../textbook/steps/47-window.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A game draws a new picture again and again.
2. x grows to the right, y grows down.
3. Begin, draw, end belongs in every round.
4. The library does the talking with Windows.

---

## Additional Resources

- [Slides of this week](WEEK066-SLIDES.pdf)
- [Every step in GDB](WEEK066a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/47-window.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 65](../WEEK065/WEEK065.md) | [All weeks](../README.md#syllabus) | [Week 67](../WEEK067/WEEK067.md)
