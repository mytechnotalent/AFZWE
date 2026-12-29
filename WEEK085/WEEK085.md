# Week 85: Light and Shaders: A Program Inside the Graphics Card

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

- Say what a graphics card is, and why it is so quick
- Write a small program for it
- Make far things dark and near ones bright
- Build fog, night vision and flickering lamps

This week belongs to **Chapter 59: Light and shaders** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 84

Last week was about *Floors and Ceilings: The Shape of a Leaf and Drawing It*. You should be able to explain these sentences in your own words:

- Begin with a large square and cut it at every node
- A fan of triangles fills a convex shape
- Floor and ceiling have the same shape
- Flats have 64 by 64 points

---

Your world is there, but it looks flat. Every wall of a room is equally bright, whether it is near or far. In reality, a lamp in your hand lights up what is near, and the end of a long hall lies in the dark. For this we must calculate something for **every single pixel**. And that is a job for another machine.

---

## Part 1: A million pixels

Our window has 640 × 400 = 256,000 points. On a large screen it is 8 million. And that 60 times per second, with 10 or 20 calculations for each point. Even a quick processor would need all its time for it.

But look at the work: **every pixel needs the same calculation, and no pixel needs to know anything about the others.** You remember chapter 44, where one instruction worked on four floats. And chapter 45, where several cores worked side by side. The graphics card takes both ideas as far as they go:

|                             | **Processor**                              | **Graphics card**                                |
| --------------------------- | ------------------------------------------ | ------------------------------------------------ |
| How many calculate at once? | a few cores                                | thousands of small lanes                         |
| How quick is each one?      | very                                       | medium                                           |
| What is it good at?         | many different things, one after the other | the same thing, a million times                  |
| Compare it with             | a few clever craftspeople                  | a stadium full of people with pocket calculators |

The small programs for these lanes are called shaders. “To shade” means to give light and shadow.

---

## Part 2: Another language

The card in your computer doesn’t understand x64 instructions. And the one in the computer of your friend speaks yet another machine language. If we wrote machine code for one card, the game would only run there.

So the makers of cards agreed on something: programs for the card are written as **text**, in a language called GLSL. The driver of each card has a compiler and translates it when the game starts. This is the only place in our engine where a line isn’t assembler. **The card allows nothing else.** Here is the complete program:

```nasm
#version 330
// Light of the engine. The card runs this for every point of the window.

in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;
out vec4 finalColor;

void main() {
    vec4 paint = texture(texture0, fragTexCoord);
    if (paint.a < 0.5) discard;
    float far = 1.0 / gl_FragCoord.w;
    float shade = fragColor.r * (0.5 + 1.8 / (1.0 + far / 400.0));
    finalColor = vec4(pow(paint.rgb * shade, vec3(0.75)), 1.0);
}
```

Don’t be afraid, you know nearly every idea in it:

| **In the shader**      | **You know it as**                                           |
| ---------------------- | ------------------------------------------------------------ |
| `vec4`, `vec3`, `vec2` | 4, 3 or 2 floats side by side, like an `xmm` register        |
| `in`                   | values that come in: the place in the picture and the color of the corner |
| `uniform`              | a value that is the same for all pixels                      |
| `out`                  | the result, the color of this pixel                          |
| `texture(...)`         | reads a point of a picture                                   |
| `paint.a`              | the fourth float: how clear it is                            |
| `discard`              | `ret` without a result: this pixel stays as it is            |
| `paint.rgb * shade`    | `mulps`: three multiplications at once                       |
| `main`                 | is called once **for each pixel**                            |

### What it calculates

1. Read the color of the picture at this place.
2. Is it clear? Then stop. That is why you will see through grates and around enemies.
3. How far is it? The card keeps 1 / depth in `gl_FragCoord.w`. So 1 divided by it is the depth. You know this number from chapter 53.
4. Calculate the light: at the distance 0 it is 0.5 + 1.8 = 2.3 times as bright. At 400 units it is 0.5 + 0.9 = 1.4 times. Very far away 0.5 remains. Multiply it by the light of the room.
5. The last line makes dark places a bit brighter, because our eyes see differences in the dark much better than in bright light.

> **Stop and predict**
>
> Set the light of a room to 0 in the editor. How bright is a wall there, near and far? Which operation in the shader is responsible for it?

It is black, everywhere. The light of the room is a **factor**: 0 times something stays 0. A room without light is really dark, even right in front of your nose.

![Figure](img/WEEK085-FIG01.png)

![light](light.png)

*Without and with our shader.*

---

## Part 3: How it gets onto the card

The text must come into the program. NASM has an instruction for this, `incbin`. It means: **take this file and put all its bytes here.** So `light.fs` becomes a part of your program, and nobody can lose it:

**`engine/light.asm`**

```nasm
Text_Of_Shader:
  incbin    "light.fs"                                          ; the whole file, byte by byte
  db        0                                                   ; end of the text
```

`LoadShaderFromMemory` gives the text to the driver. Back comes a struct with 16 bytes: the number of the finished program, and an address. As you know from chapter 47, Windows returns such a struct in a hidden way. **You** give the address of the room in `rcx`, and the first real value moves to `rdx`. The function fills the room:

**`engine/light.asm`**

```nasm
.Load_Light_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Shader]                                       ; here the 16 bytes should go
  xor       edx, edx                                            ; the usual program for corners
  lea       r8, [Text_Of_Shader]                                ; our program for points
  call      LoadShaderFromMemory                                ; build it
  mov       eax, [Shader]                                       ; load the number
.Load_Light_Pop_Registers:
```

`Start_Light` says “from now on, use this program”, and `Stop_Light` goes back to the usual one.

> **Look deeper**
>
> What if there is a mistake in the text? The compiler in the driver complains, and raylib writes its words into the terminal, with a line number. Then it uses its own simple shader. So always read the messages in the terminal when your light doesn’t look as you want.

---

## Part 4: The code of this lesson

**`engine/light.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern BeginShaderMode                                          ; lets our shader draw
extern EndShaderMode                                            ; lets the usual shader draw
extern LoadShaderFromMemory                                     ; builds a program for the card

global Load_Light                                               ; builds our shader
global Start_Light                                              ; lets our shader draw
global Stop_Light                                               ; lets the usual shader draw

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Of_Shader:
  incbin    "light.fs"                                          ; the whole file, byte by byte
  db        0                                                   ; end of the text

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    8                                                   ; begin at a multiple of 8
Shader:
  resq      2                                                   ; its number and one address

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Builds our shader.
;
; @details The card has its own compiler. It gets the text.
;
; @param   None
; @retval  eax  number of the shader
;
Load_Light:
.Load_Light_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Shader]                                       ; here the 16 bytes should go
  xor       edx, edx                                            ; the usual program for corners
  lea       r8, [Text_Of_Shader]                                ; our program for points
  call      LoadShaderFromMemory                                ; build it
  mov       eax, [Shader]                                       ; load the number
.Load_Light_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Lets our shader draw.
;
; @details Call it after Start_View.
;
; @param   None
; @retval  None
;
Start_Light:
.Start_Light_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Shader]                                       ; Windows wants the address
  call      BeginShaderMode                                     ; use it
.Start_Light_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Lets the usual shader draw.
;
; @details Call it before Stop_View.
;
; @param   None
; @retval  None
;
Stop_Light:
.Stop_Light_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      EndShaderMode                                       ; use the usual one
.Stop_Light_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller
```

The world with light:

**`WEEK085/light.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Walls                                               ; draws all walls of the map
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern To_Front                                                 ; arrow in front of the eye

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Light", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        600.0, 60.0, 56.0                                   ; X, Y and height
  dd        35.0                                                ; degrees where it looks
Turn_Speed:
  dd        90.0                                                ; degrees in one second
Fly_Speed:
  dd        200.0                                               ; units in one second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Flies through rooms with our own light.
;
; @details The shader runs once for every point of the window.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  call      Load_Colors                                         ; load the colors
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  call      Load_Light                                          ; build the shader
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       ecx, KEY_LEFT                                       ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Right:
  mov       ecx, KEY_RIGHT                                      ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Fly                                           ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Fly:
  mov       ecx, KEY_UP                                         ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_World                                         ; branch if it is
  movss     xmm2, [Fly_Speed]                                   ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  movss     xmm0, [To_Front]                                    ; X of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye]                                         ; add the old place
  movss     [Eye], xmm0                                         ; store it
  movss     xmm0, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye+4]                                       ; add the old place
  movss     [Eye+4], xmm0                                       ; store it
.main_World:
  call      Set_View                                            ; make the three arrows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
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
> 1. Change 400.0 to 100.0 in `light.fs`. What becomes of the end of the hall?
> 2. Change `vec3(0.75)` to `vec3(1.0)`, then to `vec3(0.4)`.
> 3. Write a mistake into the shader on purpose, for example `vec5`. Read what the terminal says.

---

## Part 5: Common mistakes

- **The picture is black.** The result was never stored in `finalColor`, or its light is 0.
- **Numbers without a point.** `1 / 3` is 0 in GLSL, as with `div`. Write `1.0 / 3.0`.
- **The names are wrong.** `fragTexCoord`, `fragColor` and `texture0` are names that raylib expects. Another name gets no value.
- **`Start_Light` in front of `Start_View`.** Changing the view sends out everything that was drawn before. Keep the order: view, light, draw, light off, view off.
- **The zero at the end of the text is missing.** The compiler reads on into the next data.

See every line of the programs of this chapter at work in [WEEK085a.md](WEEK085a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Who does it?

Write P for the processor or G for the graphics card. Who should do this work?

\_\_\_\_\_\_\_\_ read a WAD file

\_\_\_\_\_\_\_\_ make 8 million pixels darker

\_\_\_\_\_\_\_\_ decide if an enemy shoots

\_\_\_\_\_\_\_\_ mix fog into each pixel

\_\_\_\_\_\_\_\_ find the room of the player

\_\_\_\_\_\_\_\_ turn 100,000 corners with a matrix

### 2. Calculate the light

The light of a room is 0.8. How large is `shade` at the distance 0, 400, 1200 and 3600? Use 0.8 × (0.5 + 1.8 / (1 + far / 400)).

### 3. Translate it

Which SSE instructions would do the same as this line? `vec3 c = p.rgb * s;` You need one to make four copies of `s`, and one to multiply. (Look at chapter 44.)

### 4. Be the repair shop

In `broken.fs` far things should be dark, but the end of the hall is as bright as the pillar in front. One line gets the distance wrong. Which one?

![broken](broken.png)

![fixed](fixed.png)

*Wrong and right.*

### 5. Night vision

Write `night.fs` and `night.asm`. First make one number out of red, green and blue, their average. Then use it mostly for green. It looks like the display of a soldier.

![night](night.png)

![fog](fog.png)

*Tasks 5 and 6.*

### 6. Fog

Write `fog.fs`. Calculate a number `f` from 0 (near) to 1 (900 units away). Then mix the color of the wall with the color of the fog: `mix(c, fog, f)`. This is interpolation, once again. Which formula stands behind `mix`?

### 7. A lamp that breathes

Write `lamp.asm`. The light of the hall grows and fades softly between 40 and 240. For this you need no new shader at all. Why not?

### 8. For the game

Invent a look of your own for your game: only four steps for each color as in `poster.fs`, everything in amber, or colors that turn into gray when the player is hurt. For the last one, the shader must know the health. You can put it into the green part of the corner color, because our shader only reads the red one. Write a plan first: which number, from where to where?

![poster](poster.png)

*Few colors, hard edges: `poster.fs`.*

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. Why is a graphics card quicker than a processor for pixels?
2. How often does `main` of our shader run?
3. Who translates the text of a shader, and when?
4. What does `discard` do?
5. What is `gl_FragCoord.w`?
6. What does `incbin` do?
7. *Chapter 44:* How many floats does an `xmm` register hold?
8. *Chapter 53:* What does the matrix calculate?
9. *Chapter 55:* Where does the light of a room come from?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK085`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK085
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: the far end is as bright as the near one. |
| [fixed.asm](fixed.asm) | Solution: the card gives one divided by the depth. *(solution of an exercise)* |
| [fog.asm](fog.asm) | Solution: green fog hides what is far away. *(solution of an exercise)* |
| [lamp.asm](lamp.asm) | Solution: a lamp in the hall that breathes. *(solution of an exercise)* |
| [light.asm](light.asm) | The map with light that gets weaker with the distance. |
| [night.asm](night.asm) | Solution: everything looks as through a night scope. *(solution of an exercise)* |
| [poster.asm](poster.asm) | Solution: only four steps for each color. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK085a.md](WEEK085a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [59-shaders.pdf](../textbook/steps/59-shaders.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A shader runs once for every pixel.
2. The card works on very many pixels at the same time.
3. Your program sends numbers to the shader as uniforms.
4. Distance makes things dark.
5. A shader has mistakes too, so read its messages.

---

## Glossary

|              |                                                   |
| ------------ | ------------------------------------------------- |
| **shader**   | A small program that runs on the graphics card.   |
| **GLSL**     | The language in which our shader is written.      |
| **driver**   | The program of the system that talks to the card. |
| **uniform**  | A value that is the same for all pixels.          |
| **fragment** | A pixel that is being calculated.                 |

---

## Additional Resources

- [Slides of this week](WEEK085-SLIDES.pdf)
- [Every step in GDB](WEEK085a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/59-shaders.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 84](../WEEK084/WEEK084.md) | [All weeks](../README.md#syllabus) | [Week 86](../WEEK086/WEEK086.md)
