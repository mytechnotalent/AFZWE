# Week 78: The Map: Vertexes, Linedefs, Sidedefs, Sectors and Things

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

- Say what vertexes, linedefs, sidedefs, sectors and things are
- Read all five lists with one single function
- Draw a map from above
- Let the map stand up

This week belongs to **Chapter 55: The map: points, lines, sides and sectors** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 77

Last week was about *The WAD File: Header, Lumps and Directory*. You should be able to explain these sentences in your own words:

- A WAD has a header, lumps and a directory
- The header says where the directory is
- Eight letters fit into one register
- Then one comparison finds a name
- Check every number that comes from a file

---

Open Ultimate Doom Builder and draw a square. What do you get? A room. You have drawn four lines and nothing else, but suddenly there are walls, a floor and a ceiling. In this chapter you will see what the editor really saves. And your engine will read it, to the last byte.

---

## Part 1: Five lists

A map is a drawing, seen from above, like the plan of a house. It consists of five lists:

| **Lump**   | **In the editor** | **Bytes** | **What one entry says**                                      |
| ---------- | ----------------- | --------- | ------------------------------------------------------------ |
| `VERTEXES` | vertex            | 4         | A corner: X and Y.                                           |
| `LINEDEFS` | linedef           | 14        | A line from one corner to another one. What does it do? Which sides does it have? |
| `SIDEDEFS` | sidedef           | 30        | One side of a line: which pictures are on it, and which room is there? |
| `SECTORS`  | sector            | 26        | A room: how high are floor and ceiling, how bright is it, which pictures? |
| `THINGS`   | thing             | 10        | Something that stands there: place, angle and kind.          |

The order isn’t by chance. Each list points at another one, **with numbers**:

![Figure](img/WEEK078-FIG01.svg)

*A line knows its corners and its sides. A side knows its room.*

### Sides

This is the cleverest idea in the whole format. Walk along a line, from its start to its end. On your right hand is its front side, on your left hand its back side.

![Figure](img/WEEK078-FIG02.svg)

*The red line has two sides, for it touches two rooms. The black ones have only one.*

- **A line with one side** is a wall. Behind it there is nothing.
- **A line with two sides** is a border between two rooms. You can look and walk through it, if there is room enough.

And there is no list of walls and no list of doors! A step is only a line between two rooms whose floors have different heights. A door is a room whose ceiling is as low as its floor. **Everything comes from floors, ceilings and lines.**

> **Stop and predict**
>
> A window: you can look through it into the next room, but you can’t walk through. How would you build it from sectors, floors and ceilings?

You make a thin room between two others. Its floor is higher than a step, its ceiling lower. So you see through the gap, and your legs don’t get through. You will do this yourself in chapter 71.

### How far does a map reach?

All numbers are words, 16 bits with a sign: from −32,768 to 32,767. A player is 56 units high, a door 128 wide. So a map can be about 500 doors wide. That is enough.

---

## Part 2: From the file to the memory

The entries in the file are small, because memory was expensive in 1993. A linedef has 14 bytes, seven words:

| **Place** | **Meaning**                              | **In our struct**      |
| --------- | ---------------------------------------- | ---------------------- |
| 0, 2      | numbers of both corners                  | `x1`, `y1`, `x2`, `y2` |
| 4         | flags: bit 0 blocks, bit 2 has two sides | `flags`                |
| 6         | action: door, lift, exit …               | `action`               |
| 8         | tag: number of the rooms that it moves   | `tag`                  |
| 10, 12    | numbers of both sides, `FFFF` means none | `front`, `back`        |

We could use the bytes as they are. But then for each line we would search four numbers in other lists, in every picture again. So we do it **once** while loading. Our `Line` holds the places of its corners as floats and the **addresses** of its sides:

**`engine/engine.inc`**

```nasm
struc Line                                                      ; one line of the map, 48 bytes
.x1:
  resd      1                                                   ; start, from west to east
.y1:
  resd      1                                                   ; start, from south to north
.x2:
  resd      1                                                   ; end, from west to east
.y2:
  resd      1                                                   ; end, from south to north
.flags:
  resd      1                                                   ; what is special about it
.action:
  resd      1                                                   ; what it does when it is used
.tag:
  resd      1                                                   ; rooms that it changes
.pad:
  resd      1                                                   ; fills up to 48 bytes
.front:
  resq      1                                                   ; address of its right side
.back:
  resq      1                                                   ; address of its left side, or 0
endstruc
```

It has 48 bytes instead of 14, but it is quick. You see the same trade in many programs: **more memory for less time.**

`Read_Line` does this translation. First the corners. X and Y are two floats, together 8 bytes, so one `mov` with `rax` copies both:

**`engine/map.asm`**

```nasm
Read_Line:
.Read_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address in the file
  mov       r12, rdx                                            ; keep the address in memory
  lea       rcx, [Vertex_List]                                  ; load address of the corners
  movzx     edx, word [rbx]                                     ; load the number of the start
  call      Get_Item                                            ; find it
  mov       rax, [rax]                                          ; load X and Y at once
  mov       [r12+Line.x1], rax                                  ; store both
```

And `Get_Item` finds an entry by its number. It is the old formula from chapter 34: address of the first one plus number times size. But first it asks if the number is allowed:

**`engine/map.asm`**

```nasm
.Get_Item_Compare:
  cmp       edx, [rcx+List.count]                               ; compare with the count
  jb        .Get_Item_Find                                      ; branch if it is there
  inc       dword [Faults]                                      ; count the fault
  xor       edx, edx                                            ; use the first one instead
.Get_Item_Find:
  imul      edx, [rcx+List.own]                                 ; bytes before this entry
  mov       rax, [rcx+List.items]                               ; address of the first one
  add       rax, rdx                                            ; address of this one
  ret                                                           ; return to caller
```

If a line points at corner 900 and there are only 79, the map is broken. We don’t stop in the middle of loading. We count the fault, use entry 0, and at the end `Load_Map` refuses the whole map. So nothing bad can happen on the way.

---

## Part 3: One function for five lists

Every list is read in the same way: find the lump, divide its size by the size of an entry, get memory, and call a small function for each entry. Only four things are different. So they stand in a table:

**`engine/map.asm`**

```nasm
Vertex_List:
  dq        "VERTEXES", Read_Vertex, 0                          ; name and reader, no items yet
  dd        0, 4, Vertex_size, 0                                ; count, bytes there and here
Sector_List:
```

The second number is the **address of a function**. You know function pointers from chapter 36. `Read_List` doesn’t know what it is reading. It just calls what the table says:

**`engine/map.asm`**

```nasm
.Read_List_Next:
  test      r14d, r14d                                          ; is there one more?
  jz        .Read_List_Good                                     ; branch if not
  mov       rcx, r12                                            ; load the address in the file
  mov       rdx, r13                                            ; load the address in memory
  call      [rbx+List.reader]                                   ; the list knows its reader
  mov       eax, [rbx+List.disk]                                ; load the bytes in the file
  add       r12, rax                                            ; go to the next one there
  mov       eax, [rbx+List.own]                                 ; load the bytes in memory
  add       r13, rax                                            ; go to the next one here
  dec       r14d                                                ; one less to do
  jmp       .Read_List_Next                                     ; repeat
```

And the order in the table is important: sectors before sides, sides before lines. A line needs the address of its side, so the side must be there first.

**`WEEK078/lists.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Load_Map                                                 ; loads all lists of a map
extern printf                                                   ; writes text on the screen
extern Vertex_List                                              ; all corners of the map

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Form:
  db        "%-8.8s %4d", 10, 0                                 ; name and number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows how long each list of the map is.
;
; @details The five lists lie one behind the other.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       rbx, [Vertex_List]                                  ; begin with the first list
  mov       r12d, 5                                             ; there are five lists
.main_Next:
  lea       rcx, [Form]                                         ; load address of the line
  lea       rdx, [rbx+List.name]                                ; load address of the name
  mov       r8d, [rbx+List.count]                               ; load the number of entries
  call      printf                                              ; show the line
  add       rbx, List_size                                      ; go to the next list
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 lists
Built: lists.exe
PS> .\lists.exe
VERTEXES   79
SECTORS    16
SIDEDEFS   79
LINEDEFS   75
THINGS     21
```

Compare with the last chapter: 1050 bytes of linedefs / 14 = 75. It fits.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK078`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK078
```

| Program | What it does |
| --- | --- |
| [above.asm](above.asm) | Draws a map from above. |
| [actions.asm](actions.asm) | Solution: lines that do something are red. *(solution of an exercise)* |
| [broken.asm](broken.asm) | A program with a mistake: the map is upside down. |
| [fixed.asm](fixed.asm) | Solution: Y of the map goes up, Y of the screen goes down. *(solution of an exercise)* |
| [frame.asm](frame.asm) | The map stands up: every line becomes a frame. |
| [lists.asm](lists.asm) | Counts what is on a map. |
| [rooms.asm](rooms.asm) | Solution: shows all rooms of a map. *(solution of an exercise)* |
| [things.asm](things.asm) | Solution: the map with all its things. |
| [walker.asm](walker.asm) | Solution: the player walks over the map. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 above
PS> .\above.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK078a.md](WEEK078a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [55-map.pdf](../textbook/steps/55-map.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Vertexes are points, linedefs connect them.
2. Sidedefs carry the textures, sectors carry the heights.
3. Things are the player, enemies and items.
4. One function can read five lists if you tell it the sizes.

---

## Additional Resources

- [Slides of this week](WEEK078-SLIDES.pdf)
- [Every step in GDB](WEEK078a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/55-map.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 77](../WEEK077/WEEK077.md) | [All weeks](../README.md#syllabus) | [Week 79](../WEEK079/WEEK079.md)
