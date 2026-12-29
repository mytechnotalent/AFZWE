# Week 46: Project: A Text Adventure, the Engine and the Loop of Every Game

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

- Build a program with seven functions
- Store a whole world in tables
- Explain why a good engine knows nothing about the world
- Make the world larger without touching the code

This week belongs to **Chapter 33: Project: a text adventure** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 45

Last week was about *Project: A Text Adventure, Planning a World as a Table*. You should be able to explain these sentences in your own words:

- A world is data, not code
- A chain of comparisons grows with every room, a table does not
- One row for one room
- Plan the map on paper first

---

## Part 1: Reading the table

Where does room 3 begin? Every room has the same size. So it lies 3 × 32 bytes behind the first one:

**`WEEK046/adventure.asm`**

```nasm
Find_Room:
.Find_Room_Calculate:
  mov       eax, ecx                                            ; load the number
  imul      eax, ROOM_SIZE                                      ; how far behind the first one?
  lea       rcx, [Rooms]                                        ; load address of the first one
  add       rax, rcx                                            ; add the distance
  ret                                                           ; return to caller
```

And now the whole walking, for every room and every direction, that ever was or ever will be:

**`WEEK046/adventure.asm`**

```nasm
Walk:
.Walk_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the way
  mov       ecx, [Place]                                        ; load the room of the player
  call      Find_Room                                           ; get its address
  mov       ebx, [rax+WAYS+rbx*4]                               ; where does this way go?
.Walk_Check:
  lea       rcx, [Say_Wall]                                     ; expect a wall
  cmp       ebx, NO_WAY                                         ; is there no way?
  je        .Walk_Say                                           ; right, say it
  cmp       ebx, GOAL                                           ; is it the locked room?
  jne       .Walk_Go                                            ; no, go on
  lea       rcx, [Say_Locked]                                   ; expect that the key is missing
  cmp       dword [Items+KEY*ITEM_SIZE+WHERE], BAG              ; is it in the bag?
  jne       .Walk_Say                                           ; no, say it
.Walk_Go:
  mov       [Place], ebx                                        ; the player is in the new room
  call      Show_Room                                           ; show it
  jmp       .Walk_Pop_Registers                                 ; done
.Walk_Say:
  call      puts                                                ; say why not
.Walk_Pop_Registers:
```

The heart is a single instruction: `mov ebx, [rax+WAYS+rbx*4]`. `rax` is the address of the room, `WAYS` is the distance to the four numbers, and `rbx` is the direction from 0 to 3. Each number has 4 bytes. One instruction replaces twenty questions.

> **Stop and predict**
>
> The player is in the storage, room 3, and types `w`. Which number does the instruction load, and where does the player go?
>
> My answer: \_\_\_\_\_\_\_\_

It loads the 1, and that is the corridor.

---

## Part 2: The engine and the world

Read the function `Walk` again and search for the word *corridor*. It isn’t there. **The code doesn’t know which building it is.** It only knows what a room is. The building lives in the table.

A program like this is called an engine. It is the part that stays the same, whatever world you give it. Doom was made this way in 1993, and that is why people still make new worlds for it today, more than thirty years later: the engine reads them from a file, and nobody has to touch the code.

This idea is the reason why this book exists. In Part 5 you build an engine that knows what a wall, a floor and a door is, but nothing about any level. And in Part 6 you draw the level in Ultimate Doom Builder.

> **Look deeper**
>
> Our engine isn’t pure yet. It knows that room 4 is locked and that thing 0 is the key: `GOAL` and `KEY` stand in the code. In a better engine the lock would be part of the table. One of your exercises repairs that.

---

## Part 3: The loop of every game

**`WEEK046/adventure.asm`**

```nasm
.main_Next:
  call      getchar                                             ; read one letter
  cmp       eax, 'q'                                            ; quit?
  je        .main_Pop_Registers                                 ; branch if it is
  cmp       eax, -1                                             ; is there no more input?
  je        .main_Pop_Registers                                 ; branch if there is none
  mov       ecx, eax                                            ; load the letter
  call      Obey                                                ; do it
  cmp       dword [Place], GOAL                                 ; is the player in the last room?
  jne       .main_Next                                          ; no, go on
```

Read what the player wants. Change the world. Look if the game is over. Do it again. This is the game loop. Your 3D engine will have the same one. Only it will not wait for a letter, it will run 60 times per second, and it will draw a picture each time.

---

## Part 4: The code of this lesson

The program has seven functions. This table shows who calls whom:

| **Function**  | **Its promise**                   | **It calls**                         |
| ------------- | --------------------------------- | ------------------------------------ |
| `Find_Room`   | gives the address of a room       | nobody                               |
| `Show_Things` | shows all things at one place     | `printf`                             |
| `Show_Room`   | shows the room of the player      | `Find_Room`, `Show_Things`           |
| `Take_Things` | puts everything here into the bag | `Show_Things`                        |
| `Walk`        | goes one way, if it can           | `Find_Room`, `Show_Room`             |
| `Obey`        | does what one letter says         | `Take_Things`, `Show_Things`, `Walk` |
| `main`        | plays until it is over            | `Show_Room`, `Obey`                  |

`Show_Things` is used in three ways: for the room, for the bag, and for the words *You take*. It gets the place and the line of text as parameters. One function, three jobs, and none of them knows about the others.

**`WEEK046/adventure.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen
extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

NAME                          equ 0                             ; in both: address of its name
TEXT                          equ 8                             ; in a room: address of its text
WAYS                          equ 16                            ; in a room: the four ways
ROOM_SIZE                     equ 32                            ; bytes of one room
WHERE                         equ 8                             ; in a thing: number of its room
ITEM_SIZE                     equ 16                            ; bytes of one thing
ITEMS                         equ 2                             ; number of things
NO_WAY                        equ -1                            ; there is only a wall
BAG                           equ -2                            ; the thing is in the bag
START                         equ 0                             ; first room
GOAL                          equ 4                             ; last room, it is locked
KEY                           equ 0                             ; thing that opens it

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_0:
  db        "Lobby", 0                                          ; name of room 0
Text_0:
  db        "A dead screen. Rain at the window.", 0             ; what you see in room 0
Name_1:
  db        "Corridor", 0                                       ; name of room 1
Text_1:
  db        "Cables hang from the ceiling. "                    ; what you see in room 1
  db        "Somewhere a fan runs.", 0                          ; second part
Name_2:
  db        "Office", 0                                         ; name of room 2
Text_2:
  db        "Cold coffee. Somebody left in a hurry.", 0         ; what you see in room 2
Name_3:
  db        "Storage", 0                                        ; name of room 3
Text_3:
  db        "Shelves full of old computers.", 0                 ; what you see in room 3
Name_4:
  db        "Server room", 0                                    ; name of room 4
Text_4:
  db        "A thousand green lights. You made it.", 0          ; what you see in room 4
Item_0:
  db        "a keycard", 0                                      ; name of thing 0
Item_1:
  db        "a flashlight", 0                                   ; name of thing 1
Rooms:
  dq        Name_0, Text_0                                      ; room 0
  dd        1, -1, -1, -1                                       ; north, south, west, east
  dq        Name_1, Text_1                                      ; room 1
  dd        4, 0, 2, 3                                          ; north, south, west, east
  dq        Name_2, Text_2                                      ; room 2
  dd        -1, -1, -1, 1                                       ; north, south, west, east
  dq        Name_3, Text_3                                      ; room 3
  dd        -1, -1, 1, -1                                       ; north, south, west, east
  dq        Name_4, Text_4                                      ; room 4
  dd        -1, 1, -1, -1                                       ; north, south, west, east
Items:
  dq        Item_0                                              ; thing 0
  dd        2, 0                                                ; its room, and 4 free bytes
  dq        Item_1                                              ; thing 1
  dd        3, 0                                                ; its room, and 4 free bytes
Place:
  dd        START                                               ; room of the player
Form_Room:
  db        10, "== %s ==", 10, "%s", 10, 0                     ; name and text of a room
Form_See:
  db        "You see %s.", 10, 0                                ; thing in the room
Form_Have:
  db        "You carry %s.", 10, 0                              ; thing in the bag
Form_Take:
  db        "You take %s.", 10, 0                               ; thing that was taken
Say_Help:
  db        "Type n, s, w, e to walk, t to take, "              ; first part of the help
  db        "b for the bag, q to quit.", 0                      ; second part
Say_Wall:
  db        "There is only a wall.", 0                          ; no way
Say_Locked:
  db        "The door is locked. "                              ; first part
  db        "A small red light waits for a card.", 0            ; second part
Say_Won:
  db        "You are in. "                                      ; first part of the end
  db        "This is where your next story begins.", 0          ; second part

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the address of a room.
;
; @details All rooms have the same size, so a multiplication is enough.
;
; @param   ecx  number of the room
; @retval  rax  address of the room
;
Find_Room:
.Find_Room_Calculate:
  mov       eax, ecx                                            ; load the number
  imul      eax, ROOM_SIZE                                      ; how far behind the first one?
  lea       rcx, [Rooms]                                        ; load address of the first one
  add       rax, rcx                                            ; add the distance
  ret                                                           ; return to caller

;
; @brief   Shows all things that are at one place.
;
; @details The place is a room or the bag.
;
; @param   ecx  number of the place
; @param   rdx  line for one thing
; @retval  None
;
Show_Things:
.Show_Things_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12d, ecx                                           ; keep the place
  mov       r13, rdx                                            ; keep the line
  lea       rbx, [Items]                                        ; load address of the first thing
  mov       r14d, ITEMS                                         ; load the number of things
.Show_Things_Next:
  cmp       [rbx+WHERE], r12d                                   ; is the thing here?
  jne       .Show_Things_Skip                                   ; no, go on
  mov       rcx, r13                                            ; load address of the line
  mov       rdx, [rbx+NAME]                                     ; load address of the name
  call      printf                                              ; show it
.Show_Things_Skip:
  add       rbx, ITEM_SIZE                                      ; go to the next thing
  dec       r14d                                                ; one thing less
  jnz       .Show_Things_Next                                   ; repeat for all things
.Show_Things_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows where the player is and what lies there.
;
; @details It only reads the table. It knows no room by name.
;
; @param   None
; @retval  None
;
Show_Room:
.Show_Room_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, [Place]                                        ; load the room of the player
  call      Find_Room                                           ; get its address
  lea       rcx, [Form_Room]                                    ; load address of the line
  mov       rdx, [rax+NAME]                                     ; load address of the name
  mov       r8, [rax+TEXT]                                      ; load address of the text
  call      printf                                              ; show both
  mov       ecx, [Place]                                        ; load the room of the player
  lea       rdx, [Form_See]                                     ; load address of the line
  call      Show_Things                                         ; show what lies here
.Show_Room_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Puts everything in this room into the bag.
;
; @details A thing is taken by writing another place into it.
;
; @param   None
; @retval  None
;
Take_Things:
.Take_Things_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, [Place]                                        ; load the room of the player
  lea       rdx, [Form_Take]                                    ; load address of the line
  call      Show_Things                                         ; say what is taken
  mov       eax, [Place]                                        ; load the room of the player
  lea       rbx, [Items]                                        ; load address of the first thing
  mov       r12d, ITEMS                                         ; load the number of things
.Take_Things_Next:
  cmp       [rbx+WHERE], eax                                    ; is the thing here?
  jne       .Take_Things_Skip                                   ; no, go on
  mov       dword [rbx+WHERE], BAG                              ; put it into the bag
.Take_Things_Skip:
  add       rbx, ITEM_SIZE                                      ; go to the next thing
  dec       r12d                                                ; one thing less
  jnz       .Take_Things_Next                                   ; repeat for all things
.Take_Things_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Goes through one of the four ways, if it can.
;
; @details 0 is north, 1 is south, 2 is west, 3 is east.
;
; @param   ecx  number of the way
; @retval  None
;
Walk:
.Walk_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the way
  mov       ecx, [Place]                                        ; load the room of the player
  call      Find_Room                                           ; get its address
  mov       ebx, [rax+WAYS+rbx*4]                               ; where does this way go?
.Walk_Check:
  lea       rcx, [Say_Wall]                                     ; expect a wall
  cmp       ebx, NO_WAY                                         ; is there no way?
  je        .Walk_Say                                           ; right, say it
  cmp       ebx, GOAL                                           ; is it the locked room?
  jne       .Walk_Go                                            ; no, go on
  lea       rcx, [Say_Locked]                                   ; expect that the key is missing
  cmp       dword [Items+KEY*ITEM_SIZE+WHERE], BAG              ; is it in the bag?
  jne       .Walk_Say                                           ; no, say it
.Walk_Go:
  mov       [Place], ebx                                        ; the player is in the new room
  call      Show_Room                                           ; show it
  jmp       .Walk_Pop_Registers                                 ; done
.Walk_Say:
  call      puts                                                ; say why not
.Walk_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Does what one letter says.
;
; @details Letters that it does not know are ignored, also the Enter key.
;
; @param   ecx  the letter
; @retval  None
;
Obey:
.Obey_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, ecx                                            ; load the letter
  cmp       eax, 't'                                            ; take?
  je        .Obey_Take                                          ; branch if it is
  cmp       eax, 'b'                                            ; bag?
  je        .Obey_Bag                                           ; branch if it is
  mov       ecx, 0                                              ; way to the north
  cmp       eax, 'n'                                            ; north?
  je        .Obey_Walk                                          ; branch if it is
  mov       ecx, 1                                              ; way to the south
  cmp       eax, 's'                                            ; south?
  je        .Obey_Walk                                          ; branch if it is
  mov       ecx, 2                                              ; way to the west
  cmp       eax, 'w'                                            ; west?
  je        .Obey_Walk                                          ; branch if it is
  mov       ecx, 3                                              ; way to the east
  cmp       eax, 'e'                                            ; east?
  je        .Obey_Walk                                          ; branch if it is
  jmp       .Obey_Pop_Registers                                 ; unknown letter
.Obey_Take:
  call      Take_Things                                         ; take everything here
  jmp       .Obey_Pop_Registers                                 ; done
.Obey_Bag:
  mov       ecx, BAG                                            ; the bag is a place too
  lea       rdx, [Form_Have]                                    ; load address of the line
  call      Show_Things                                         ; show what is in it
  jmp       .Obey_Pop_Registers                                 ; done
.Obey_Walk:
  call      Walk                                                ; go there
.Obey_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Plays until the player is in the last room or quits.
;
; @details Read a letter, obey, look if it is over: the loop of every game.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Say_Help]                                     ; load address of the help
  call      puts                                                ; show it
  call      Show_Room                                           ; show the first room
.main_Next:
  call      getchar                                             ; read one letter
  cmp       eax, 'q'                                            ; quit?
  je        .main_Pop_Registers                                 ; branch if it is
  cmp       eax, -1                                             ; is there no more input?
  je        .main_Pop_Registers                                 ; branch if there is none
  mov       ecx, eax                                            ; load the letter
  call      Obey                                                ; do it
  cmp       dword [Place], GOAL                                 ; is the player in the last room?
  jne       .main_Next                                          ; no, go on
.main_Won:
  lea       rcx, [Say_Won]                                      ; load address of the last line
  call      puts                                                ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Play it, and draw the map while you play.
> 2. Give the rooms your own names and texts. It can be a castle, a spaceship or your school. You change no instruction.
> 3. Put the keycard into the storage. How many characters did you have to change?

---

## Part 5: Common mistakes

- **A way in only one direction.** From the lobby to the corridor, but not back. Check every way in the table two times.
- **A room with a wrong size.** If one line of the table is missing, all rooms behind it lie at the wrong address.
- **A number for a room that doesn’t exist.** The program reads whatever lies behind the table.
- **Rules of the world in the code.** Ask yourself for every `cmp`: is this a rule of the engine, or a fact of this building?

See every line of the programs of this chapter at work in [WEEK046a.md](WEEK046a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Read the table

Answer only with the table `Rooms`, not with the map.

| **The player is in** | **and types** | **New room** |
| -------------------- | ------------- | ------------ |
| room 0               |               |              |
| room 1               |               |              |
| room 2               |               |              |
| room 4               |               |              |

Write a letter of your choice into the second column.

### 2. Calculate the address

`Rooms` lies at `0x4000`. At which address does room 4 begin? At which address lies the number for its way to the south? And for the way to the west of room 1?

### 3. Follow the call

The player types `n` in the lobby. Write down all functions that are called, in the right order, until the new room is on the screen.

### 4. Find the fault in the world

Somebody has added a cellar, room 5. The player goes down there from the lobby and can never come back. Which number is wrong?

```nasm
  dq        Name_5, Text_5                                      ; room 5, the cellar
  dd        -1, -1, -1, -1                                      ; north, south, west, east
```

### 5. A new room

Add a room: the roof. It lies east of the storage. A radio lies there. You need two texts, one line in the table of rooms, one thing, and a changed number in room 3. In the code only the number `ITEMS` changes. A finished version is in `larger.asm`.

### 6. Drop it

Write `drop.asm` with the new letter `d`: everything in the bag stays in this room. Look at `Take_Things`. How much of it can you use again?

### 7. A lock in the table

Make the engine pure and call it `locks.asm`. Give every room one more number: the thing that opens it, or −1 if it is open. A room now has 36 bytes, and with 4 free bytes 40. `Walk` reads the number from the new room and asks if this thing is in the bag. Then you can delete `GOAL` from `Walk`, and every door in the building can have its own key.

### 8. For the game

Draw your own world on paper, with ten rooms, three keys and one secret. Play it with a friend: you are the engine, and your friend types the letters with words. If your friend gets stuck, change the world. Then type it into the table. This is the work of a level designer, and you will do it again in Part 6, with walls that you can touch.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. What does an engine know, and what does it not know?
2. Why does every room have the same number of bytes?
3. What happens in memory when you take a thing?
4. What are the parts of a game loop?
5. What does `[rax+WAYS+rbx*4]` calculate?
6. How does the program know that there is a wall?
7. *Chapter 31:* Why do you build a large program in small steps?
8. *Chapter 32:* `Walk` does something wrong only in room 4. How do you stop the debugger exactly there?
9. *Chapter 25:* What does a good name of a function tell you?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK046`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK046
```

| Program | What it does |
| --- | --- |
| [adventure.asm](adventure.asm) | Project: a text adventure whose world is only data. |
| [drop.asm](drop.asm) | The adventure with a letter to put things down. *(solution of an exercise)* |
| [larger.asm](larger.asm) | Solution: the same program with one room and one thing more. *(solution of an exercise)* |
| [locks.asm](locks.asm) | The adventure with a lock for every room. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 adventure.asm
PS> gcc adventure.obj -o adventure.exe
PS> .\adventure.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK046a.md](WEEK046a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [33-adventure.pdf](../textbook/steps/33-adventure.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. The engine reads the table and knows no room by name.
2. A larger world needs no new code.
3. Every game repeats: ask, change, show.
4. This idea carries the whole 3D engine later.

---

## Glossary

|               |                                                              |
| ------------- | ------------------------------------------------------------ |
| **table**     | Many things of the same size, one after the other in memory. |
| **engine**    | The part of a game that works with any world.                |
| **game loop** | Read the input, change the world, show it, and begin again.  |

This is the end of Part 3. Your programs decide, repeat, listen and talk. You write functions, you keep the contract, and you find your own mistakes. In Part 4 you learn how data is organized, how the system gives you memory, files and windows. And at its end stands a real 2D game.

---

## Additional Resources

- [Slides of this week](WEEK046-SLIDES.pdf)
- [Every step in GDB](WEEK046a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/33-adventure.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 45](../WEEK045/WEEK045.md) | [All weeks](../README.md#syllabus) | [Week 47](../WEEK047/WEEK047.md)
