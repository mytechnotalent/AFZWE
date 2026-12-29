# Week 83: Floors and Ceilings: Convex Shapes and the Tree of Cuts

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

- Say what convex means, and why the card needs it
- Read a tree of cuts
- Cut a shape along a line
- Ask in which room you are, and get the answer in a few steps

This week belongs to **Chapter 58: Floors and ceilings** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 82

Last week was about *Walls: Three Pieces and Doors That Need No Code*. You should be able to explain these sentences in your own words:

- A line between two rooms has an upper, a middle and a lower piece
- The heights of the sectors decide which pieces exist
- Change one height, and a door opens
- Walls are made new in every picture

---

Walls were easy: every wall has four corners. But what is the shape of a floor? A room may look like an L, like a star, or like a ring around a pillar. The card can’t draw this. This chapter shows how one clever idea makes every map simple. It is the most famous idea in the whole Doom engine.

---

## Part 1: Simple shapes

A shape is convex if every straight line between two of its points stays inside. A square is convex, and so is a hexagon. An L isn’t: the line from one end to the other leaves the shape.

![Figure](img/WEEK083-FIG01.svg)

*Every shape can be cut into convex pieces.*

Convex shapes are wonderful. You can draw them like a fan: begin at one corner and join it with all others. `Draw_Shape` has done exactly this since the last chapter. So the question is: how do we cut the map?

---

## Part 2: The tree of cuts

When you save a map, Ultimate Doom Builder starts a small helper, a *node builder*. It takes the map and draws one long straight line through all of it. Now there are two halves. It cuts each half again, and again, until every piece is convex and lies in only one room.

It writes down every cut. This makes a tree:

![Figure](img/WEEK083-FIG02.svg)

*Three cuts make four pieces. On the right the same as a tree.*

This is a BSP tree, for *binary space partitioning*: cutting space in two. A cut is a node. A finished piece is a leaf. In Doom it is called a *subsector*. Every node has two children, one for each side. You know trees like this from chapter 30 and chapter 41.

Four lumps belong to it: `NODES` with all cuts, `SSECTORS` with all leaves, `SEGS` with the edges of the leaves. (And `VERTEXES`, which you know.) A node has 28 bytes. We need 12 of them:

| **Place** | **Meaning**                                     |
| --------- | ----------------------------------------------- |
| 0, 2      | a place on the cut: X and Y                     |
| 4, 6      | the direction of the cut: X and Y               |
| 8 to 23   | two boxes around the halves; we don’t need them |
| 24        | the child on the right side                     |
| 26        | the child on the left side                      |

If bit 15 of a child is set, it is a leaf. Else it is the number of the next node. And the **last** node in the lump is the first cut.

![pieces](pieces.png)

*All leaves of our map, each in its own color. Do you see the first long cuts?*

---

## Part 3: Where am I?

Before we draw anything, look at what this tree can do. The question “in which room is the player?” will be asked hundreds of times in every picture. In a map with 1,000 rooms you would have to test 1,000 shapes.

With the tree you ask at each node only: **left or right of this cut?** That is one cross product from chapter 52. Then go to this child and ask again:

**`engine/floor.asm`**

```nasm
.Find_Leaf_Next:
  test      ebx, LEAF_BIT                                       ; is it a piece, not a cut?
  jnz       .Find_Leaf_Found                                    ; branch if it is
  mov       ecx, ebx                                            ; load the number
  call      Set_Cut                                             ; load its cut
  mov       rbx, rax                                            ; keep the node
  movss     xmm0, [rsp+32]                                      ; load X
  movss     xmm1, [rsp+36]                                      ; load Y
  call      Side_Of_Cut                                         ; on which side is it?
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; compare with 0
  ja        .Find_Leaf_Left                                     ; branch if it is left
  movzx     ebx, word [rbx+24]                                  ; go on at the right side
  jmp       .Find_Leaf_Next                                     ; repeat
.Find_Leaf_Left:
  movzx     ebx, word [rbx+26]                                  ; go on at the left side
  jmp       .Find_Leaf_Next                                     ; repeat
.Find_Leaf_Found:
```

Each question throws away about half of the map. After 10 questions, 1,000 leaves are down to about one. You have seen this before: it is the guessing game from chapter 31 and the search from chapter 42. **Divide by two again and again, and even huge things become small.**

**`WEEK083/where.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Find_Room                                                ; finds the room at a place
extern Load_Map                                                 ; loads all lists of a map
extern Make_Floors                                              ; cuts the whole map into pieces
extern printf                                                   ; writes text on the screen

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
  db        "%5.0f %5.0f   floor %3.0f", 10, 0                  ; one line
Places:
  dd        96.0, 192.0, 880.0, 256.0                           ; X and Y of two places
  dd        880.0, 560.0, 880.0, 800.0                          ; two more
  dd        1264.0, 256.0, 1500.0, 200.0                        ; and the last two
Places_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for the room at six places.
;
; @details No window is needed. The cuts are only numbers.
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
  call      Make_Floors                                         ; cut the floors
  test      eax, eax                                            ; did it work?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       rbx, [Places]                                       ; begin with the first place
.main_Next:
  movss     xmm0, [rbx]                                         ; load X
  movss     xmm1, [rbx+4]                                       ; load Y
  call      Find_Room                                           ; which room is there?
  mov       r12, rax                                            ; keep the room
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [rbx+4]                                       ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  cvtss2sd  xmm3, [r12+Sector.floor]                            ; printf wants 64 bits
  movq      r9, xmm3                                            ; the copy for printf
  call      printf                                              ; show the line
  add       rbx, 8                                              ; go to the next place
  lea       rax, [Places_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 where
Built: where.exe
PS> .\where.exe
   96   192   floor   0
  880   256   floor   0
  880   560   floor  32
  880   800   floor  64
 1264   256   floor  96
 1500   200   floor  96
```

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK083`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK083
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: there are no floors. |
| [dance.asm](dance.asm) | Solution: the floor below the eye begins to shine. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: first comes the map, then the floors are cut. *(solution of an exercise)* |
| [flood.asm](flood.asm) | Solution: the floor of the hall goes up and down. *(solution of an exercise)* |
| [pieces.asm](pieces.asm) | Shows the pieces of the map, each in its own color. |
| [rooms.asm](rooms.asm) | The whole map with floors and ceilings. |
| [where.asm](where.asm) | Solution: tells the room and the height for some places. |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK083a.md](WEEK083a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [58-floors.pdf](../textbook/steps/58-floors.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Convex means that no corner points inwards.
2. Convex shapes are easy to cut into triangles.
3. The nodes of a map are a tree of cuts.
4. Follow the tree, and you know in which room you are.

---

## Additional Resources

- [Slides of this week](WEEK083-SLIDES.pdf)
- [Every step in GDB](WEEK083a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/58-floors.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 82](../WEEK082/WEEK082.md) | [All weeks](../README.md#syllabus) | [Week 84](../WEEK084/WEEK084.md)
