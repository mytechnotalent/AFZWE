# Week 104: Testing the Map in Your Own Engine: The Last Step, and the First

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

- Test a map like a professional
- Start your engine from the editor
- Let a program of your own check a map
- See how far you have come

This week belongs to **Chapter 73: Testing the map in your own engine** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 103

Last week was about *Light, the Exit and the Curve of a Level*. You should be able to explain these sentences in your own words:

- Players walk towards the light
- An exit is an action on a line
- Quiet and loud parts take turns
- Watch somebody else play your map

---

A map is a program, too. It has inputs, states and mistakes, and **nobody writes one without mistakes.** So we test it, just as you have tested everything in this book: small steps, often, with a plan.

---

## Part 1: The test key

Until now you save in UDB, change to the terminal, and start the game. That is quick enough. But UDB can do it with a single key, F9.

1. Press F6, choose **Doom: Doom 2 (Doom format)** and open the tab **Testing**.
2. Press the green plus and give your engine a name.
3. **Application**: choose `game.exe` in the folder `67-sound`.
4. Set **Customize parameters** and write `"%F"` into the field, with the quotation marks.

![Figure](img/WEEK104-FIG01.png)

*`%F` stands for the name of the map file.*

Then press F9. UDB writes your map into a temporary file, puts its name in the place of `%F`, and starts your engine. In `main`, `ecx` is 2, and `[rdx+8]` points to that name. You wrote the lines that read it (chapter 66). **The largest map editor of the Doom world starts your program, and both understand each other.**

“Unable to start the test program, unknown error”? That happens if the engine lies in a folder that OneDrive takes care of, and often the desktop is such a folder. Copy the folder `code` to a place such as `C:\AFZWE`, and choose the program there.

---

## Part 2: Your own inspector

F4 in UDB checks a lot, but it doesn’t know **your** engine. It thinks that the action 51 is fine, and for Doom it is. Your engine ignores it, and the player stands in front of a dead switch. So we write an inspector of our own. It needs only what you already have, `Add_Wad` and `Load_Map`:

**`WEEK104/check.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
extern Place_List                                               ; all things that the map asks for
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../72-items/my_map.wad", 0                         ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Known:
  dd        0, 1, 31, 62, 11                                    ; actions of our engine
Known_End:
Form_Start:
  db        "starts of the player  %d", 10, 0                   ; it should be 1
Form_Exit:
  db        "exits                 %d", 10, 0                   ; at least 1
Form_Strange:
  db        "unknown actions       %d", 10, 0                   ; it should be 0
Form_Fault:
  db        "This file has no MAP01.", 10, 0                    ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts starts, exits and unknown actions.
;
; @details The name of a WAD may follow the name of the program.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [File_Map]                                     ; expect our own map
  cmp       ecx, 2                                              ; was a file named?
  jb        .main_Open                                          ; branch if not
  mov       r12, [rdx+8]                                        ; load its name
.main_Open:
  mov       rcx, r12                                            ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
  xor       ebx, ebx                                            ; no start so far
  mov       r10, [Place_List+List.items]                        ; begin with the first thing
  mov       r11d, [Place_List+List.count]                       ; load the number of things
.main_Thing:
  cmp       dword [r10+Place.type], 1                           ; is it the start of the player?
  sete      al                                                  ; 1 if it is
  movzx     eax, al                                             ; make it 32 bits wide
  add       ebx, eax                                            ; count it
  add       r10, Place_size                                     ; go to the next thing
  dec       r11d                                                ; one less to do
  jnz       .main_Thing                                         ; repeat for all
  lea       rcx, [Form_Start]                                   ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show the line
  xor       ebx, ebx                                            ; no exit so far
  xor       r12d, r12d                                          ; nothing strange so far
  mov       r10, [Line_List+List.items]                         ; begin with the first line
  mov       r11d, [Line_List+List.count]                        ; load the number of lines
.main_Line:
  mov       eax, [r10+Line.action]                              ; load its action
  cmp       eax, 11                                             ; is it the exit?
  jne       .main_Look                                          ; branch if not
  inc       ebx                                                 ; count it
.main_Look:
  lea       r8, [Known]                                         ; begin with the first action
  lea       r9, [Known_End]                                     ; load address behind the last one
.main_Compare:
  cmp       [r8], eax                                           ; is it this one?
  je        .main_Next                                          ; branch if it is
  add       r8, 4                                               ; go to the next action
  cmp       r8, r9                                              ; compare with the end
  jb        .main_Compare                                       ; repeat for all
  inc       r12d                                                ; nobody knows it
.main_Next:
  add       r10, Line_size                                      ; go to the next line
  dec       r11d                                                ; one less to do
  jnz       .main_Line                                          ; repeat for all
  lea       rcx, [Form_Exit]                                    ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show the line
  lea       rcx, [Form_Strange]                                 ; load address of the line
  mov       edx, r12d                                           ; load the number
  call      printf                                              ; show the line
  jmp       .main_Pop_Registers                                 ; done
.main_Fault:
  lea       rcx, [Form_Fault]                                   ; load address of the text
  call      printf                                              ; say what is wrong
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 check
Built: check.exe
PS> .\check.exe
starts of the player  1
exits                 1
unknown actions       0
```

The core is a search in a table, as in chapter 42:

**`WEEK104/check.asm`**

```nasm
.main_Look:
  lea       r8, [Known]                                         ; begin with the first action
  lea       r9, [Known_End]                                     ; load address behind the last one
.main_Compare:
  cmp       [r8], eax                                           ; is it this one?
  je        .main_Next                                          ; branch if it is
  add       r8, 4                                               ; go to the next action
  cmp       r8, r9                                              ; compare with the end
  jb        .main_Compare                                       ; repeat for all
  inc       r12d                                                ; nobody knows it
```

> **Stop and predict**
>
> There are three mistakes in `broken.wad`. `check` finds two of them. Which kind of mistake can a program hardly find?

One that is allowed, but wrong for people. In `broken.wad`, one step is 32 units high. That isn’t forbidden. It could be a wall that you should not climb. **Only a player notices that the way ends there.**

---

## Part 3: Testing like a professional

First the machine, then you, then others:

1. **F4 in UDB.** No errors were found? Go on.
2. **Your own `check`.** One start, at least one exit, no unknown action.
3. **You, the normal way.** From the start to the exit.
4. **You, the mean way.** Walk along every wall. Shoot into every corner. Press E everywhere. Go back through the door while it closes.
5. **You, without a shot.** Can one run through? Is that all right?
6. **Somebody else.** Sit beside them, and be silent. That is the hardest and most valuable test of all.

Write down every mistake with three things: **what did I do, what did I expect, what happened?** With these three, you can repair it. “It doesn’t work” helps nobody. This holds for all software in the world.

![done](done.png)

*The end. But try it with zero enemies left!*

---

## Part 4: The code of this lesson

**`WEEK104/check.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
extern Place_List                                               ; all things that the map asks for
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../72-items/my_map.wad", 0                         ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Known:
  dd        0, 1, 31, 62, 11                                    ; actions of our engine
Known_End:
Form_Start:
  db        "starts of the player  %d", 10, 0                   ; it should be 1
Form_Exit:
  db        "exits                 %d", 10, 0                   ; at least 1
Form_Strange:
  db        "unknown actions       %d", 10, 0                   ; it should be 0
Form_Fault:
  db        "This file has no MAP01.", 10, 0                    ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts starts, exits and unknown actions.
;
; @details The name of a WAD may follow the name of the program.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [File_Map]                                     ; expect our own map
  cmp       ecx, 2                                              ; was a file named?
  jb        .main_Open                                          ; branch if not
  mov       r12, [rdx+8]                                        ; load its name
.main_Open:
  mov       rcx, r12                                            ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
  xor       ebx, ebx                                            ; no start so far
  mov       r10, [Place_List+List.items]                        ; begin with the first thing
  mov       r11d, [Place_List+List.count]                       ; load the number of things
.main_Thing:
  cmp       dword [r10+Place.type], 1                           ; is it the start of the player?
  sete      al                                                  ; 1 if it is
  movzx     eax, al                                             ; make it 32 bits wide
  add       ebx, eax                                            ; count it
  add       r10, Place_size                                     ; go to the next thing
  dec       r11d                                                ; one less to do
  jnz       .main_Thing                                         ; repeat for all
  lea       rcx, [Form_Start]                                   ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show the line
  xor       ebx, ebx                                            ; no exit so far
  xor       r12d, r12d                                          ; nothing strange so far
  mov       r10, [Line_List+List.items]                         ; begin with the first line
  mov       r11d, [Line_List+List.count]                        ; load the number of lines
.main_Line:
  mov       eax, [r10+Line.action]                              ; load its action
  cmp       eax, 11                                             ; is it the exit?
  jne       .main_Look                                          ; branch if not
  inc       ebx                                                 ; count it
.main_Look:
  lea       r8, [Known]                                         ; begin with the first action
  lea       r9, [Known_End]                                     ; load address behind the last one
.main_Compare:
  cmp       [r8], eax                                           ; is it this one?
  je        .main_Next                                          ; branch if it is
  add       r8, 4                                               ; go to the next action
  cmp       r8, r9                                              ; compare with the end
  jb        .main_Compare                                       ; repeat for all
  inc       r12d                                                ; nobody knows it
.main_Next:
  add       r10, Line_size                                      ; go to the next line
  dec       r11d                                                ; one less to do
  jnz       .main_Line                                          ; repeat for all
  lea       rcx, [Form_Exit]                                    ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show the line
  lea       rcx, [Form_Strange]                                 ; load address of the line
  mov       edx, r12d                                           ; load the number
  call      printf                                              ; show the line
  jmp       .main_Pop_Registers                                 ; done
.main_Fault:
  lea       rcx, [Form_Fault]                                   ; load address of the text
  call      printf                                              ; say what is wrong
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Give `check` the maps of the last chapters. Which one has no exit?
> 2. Give it `freedoom2.wad`. How many actions doesn’t your engine know?
> 3. Play your map five times and measure the time. Do you get quicker?

---

## Part 5: Common mistakes

- **Testing only at the end.** Then ten mistakes hide each other. Test after every room.
- **Explaining while somebody plays.** You won’t be there when others play your map. If they need your words, the map is missing something.
- **Repairing the engine for one map.** If a map needs something special, ask first: would every map want this? Only then it belongs into the engine.

See every line of the programs of this chapter at work in [WEEK104a.md](WEEK104a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Repair a map

Copy `broken.wad`, open the copy in UDB and find all three mistakes. Two of them say it with `check`, the third one needs your feet.

### 2. A good report

Rewrite this message so that somebody can work with it: “Your map is broken!!! I can’t get out.” Invent what is missing.

### 3. How large is it?

Write `size.asm`. It shows the width and the depth of a map. Go through all corners with `minss` and `maxss`.

```powershell
PS> ..\engine\build.ps1 size
Built: size.exe
PS> .\size.exe
1056 units wide, 384 units deep
```

### 4. Is it fair?

Write `fair.asm`. It adds up the health of all enemies and the damage of all bullets on the map. Use a table with pairs of numbers, type and points.

```powershell
PS> ..\engine\build.ps1 fair
Built: fair.exe
PS> .\fair.exe
the enemies have  80
you can do        1122
```

### 5. More to inspect

Extend `check` and call it `known.asm`: how many things on the map doesn’t your engine know? Take care, the starts of players 2 to 4 are no mistake.

### 6. Three test players

Let three people play your map, one after the other. For each one, write down: time, where they stood still, where they died, what they said. Change only **one** thing after each one.

### 7. The whole way

Take a sheet of paper. Draw the way of one single pixel, from the click in the editor to your eye. Write at each station in which chapter you learned it. How many chapters do you get?

### 8. For the game

Finish your own level. Test it by the list above. Give it a name, write `README.txt` with your name, the name of the level, the thanks to OTEX and Freedoom and the keys. Pack the program, the WADs and the licenses into a folder, and give it to somebody. **Now you have published a game.**

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. What are the three parts of a good report?
2. Why isn’t F4 enough for your engine?
3. Which mistakes can no program find?
4. How does your engine learn the name of the map?
5. What belongs into the engine, and what into the map?
6. *Chapter 46:* What does the linker do?
7. *Chapter 24:* What does `push` do with `rsp`?
8. *Chapter 43:* Why are 0.1 + 0.2 not exactly 0.3?
9. *Chapter 48:* Why does a game multiply every speed with the time of a picture?

---

## Part 8: Where you are now

Many pages ago you didn’t know what a bit is. Look at what you can do today:

| **You know**                          | **You have built**                    |
| ------------------------------------- | ------------------------------------- |
| bits, bytes, two’s complement, floats | a calculator, a sorter, a text reader |
| registers, flags, the stack, the heap | your own memory manager               |
| cache, pages, threads                 | a text adventure and a 2D game        |
| vectors, sine, projection, shaders    | a 3D engine with your own hands       |
| how a program speaks to its system    | a level that others can play          |

And where to now?

- **Make the engine larger.** Chapter 68 has a list of ideas. Take the smallest one.
- **Read other people’s code.** FighterVex lies there, open. So does the source code of Doom itself, since 1997.
- **Learn a second language.** C will feel like assembler with fewer words. Python will feel like flying. In both you will always know what happens below.
- **Teach somebody.** You have only understood what you can explain. Open this book at chapter 1, and sit down next to somebody who knows nothing yet.

The people who built the first computers had no book like this one. They had a question, a lot of patience and the courage to make mistakes. You have all three, or you wouldn’t be on this page.

**Now it is your turn.**

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK104`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK104
```

| Program | What it does |
| --- | --- |
| [check.asm](check.asm) | Looks for three mistakes on a map. |
| [fair.asm](fair.asm) | Solution: compares health of the enemies with your bullets. *(solution of an exercise)* |
| [known.asm](known.asm) | Counts things that the engine does not know, too. *(solution of an exercise)* |
| [size.asm](size.asm) | Solution: measures a map. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 check
PS> .\check.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK104a.md](WEEK104a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [73-testmap.pdf](../textbook/steps/73-testmap.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. One key in the editor starts your engine.
2. A program can check a map for you.
3. Test every way, also the wrong ones.
4. Change one thing at a time.
5. You have built it all: the machine, the engine and the world.

---

## Glossary

|                |                                                       |
| -------------- | ----------------------------------------------------- |
| **bug report** | What did I do, what did I expect, what happened?      |
| **play test**  | Others play, and you watch in silence.                |
| **to publish** | To give something to others, so that they can use it. |

---

## Additional Resources

- [Slides of this week](WEEK104-SLIDES.pdf)
- [Every step in GDB](WEEK104a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/73-testmap.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 103](../WEEK103/WEEK103.md) | [All weeks](../README.md#syllabus)
