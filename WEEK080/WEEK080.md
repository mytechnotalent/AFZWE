# Week 80: Colors, Patches and Textures: Pictures from 1993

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

- Explain how 256 colors can be enough
- Paint a picture from columns and posts
- Put a wall picture together from patches
- Send a picture to the graphics card

This week belongs to **Chapter 56: Colors, patches and textures** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 79

Last week was about *The Map: From Above and Standing Up in 3D*. You should be able to explain these sentences in your own words:

- Find the edges of a map before you draw it
- Scale and move to make it fit the window
- A line with two heights is a wall
- The first 3D view needs only what you know already

---

A wall without a picture is just a gray area. The makers of Doom had 4 megabytes of memory for everything, less than a single photo from your phone needs today. So they saved every byte they could. Their ideas are so clever that it is worth painting every pixel yourself once.

---

## Part 1: A box with 256 crayons

A color on your screen needs four bytes: red, green, blue, and how clear it is. A picture with 128 × 128 points would need 65,536 bytes. But look at a picture of a stone wall. How many **different** colors are in it? Maybe 20.

So the game has one box with 256 colors, the palette. In a picture, there isn’t the color itself but only its **number**. A number from 0 to 255 fits into one byte. The picture needs only a quarter of the memory.

![colors](colors.png)

![canvas](canvas.png)

*All 256 colors of Freedoom. And a wall picture made of them.*

The lump `PLAYPAL` holds the palette: three bytes for each color, red, green, blue. `Load_Colors` makes four bytes out of them, once, at the beginning:

**`engine/picture.asm`**

```nasm
.Load_Colors_Next:
  movzx     eax, byte [r10+2]                                   ; load blue
  shl       eax, 8                                              ; make room
  mov       al, [r10+1]                                         ; load green
  shl       eax, 8                                              ; make room
  mov       al, [r10]                                           ; load red
  or        eax, 0xFF000000                                     ; it is not clear
  mov       [r11+rcx*4], eax                                    ; store the color
  add       r10, 3                                              ; go to the next color
  inc       ecx                                                 ; count it
  cmp       ecx, 256                                            ; compare with the number of colors
  jb        .Load_Colors_Next                                   ; repeat for all
```

Now a number becomes a color with one single `mov`. This is a lookup table. You used one in the 2D game, too.

---

## Part 2: The canvas

We need a place to paint: `Canvas`, a room for 512 × 512 points in `.bss`. Before each picture, `Clear_Canvas` fills it with zeros. A color with four zero bytes has the “clear” byte 0. It is **not black, it is glass**: you can look through it.

The number of a point is row × width + column. You know this from the 2D map and from the pixels in chapter 47.

---

## Part 3: Three kinds of pictures

### Flats

A flat is a picture for floors and ceilings. It couldn’t be simpler: 64 rows with 64 points, one byte each, 4096 bytes. No header, nothing. `Paint_Flat` needs one loop.

### Patches

An enemy isn’t a square. Most of its picture is empty. Why save what isn’t there? So a patch is saved **column by column**, and in each column only the points that exist. A piece of a column without gaps is a post:

![Figure](img/WEEK080-FIG01.svg)

*One column with two posts. `c` is the number of a color, `xx` is a byte that nobody uses.*

The lump begins with 8 bytes: width, height, and two numbers that say where the feet are. Then comes a table: for each column, the place where it begins. `Paint_Column` reads posts until it finds the byte 255:

**`engine/picture.asm`**

```nasm
.Paint_Column_Post:
  movzx     eax, byte [r10]                                     ; load where the post begins
  cmp       eax, 255                                            ; does it mean the end?
  je        .Paint_Column_Pop_Registers                         ; branch if it does
  movzx     ecx, byte [r10+1]                                   ; load the number of its points
  add       r10, 3                                              ; the points come after 3 bytes
  add       eax, ebx                                            ; Y on the canvas
.Paint_Column_Point:
  test      ecx, ecx                                            ; are there more points?
  jz        .Paint_Column_Next                                  ; branch if not
  cmp       eax, [Canvas_Height]                                ; is it on the canvas?
  jae       .Paint_Column_Skip                                  ; branch if not, also below 0
  mov       edx, eax                                            ; copy Y
  imul      edx, [Canvas_Width]                                 ; points in the rows above
  add       edx, r12d                                           ; number of this point
  movzx     r8d, byte [r10]                                     ; load the number of the color
  mov       r8d, [r11+r8*4]                                     ; load the color
  lea       r9, [Canvas]                                        ; load address of the canvas
  mov       [r9+rdx*4], r8d                                     ; paint the point
.Paint_Column_Skip:
  inc       eax                                                 ; one point down
  inc       r10                                                 ; go to the next color
  dec       ecx                                                 ; one less to do
  jmp       .Paint_Column_Point                                 ; repeat
.Paint_Column_Next:
  inc       r10                                                 ; the byte after them means nothing
  jmp       .Paint_Column_Post                                  ; next post
```

> **Stop and predict**
>
> Look at the line `cmp eax, [Canvas_Height]` and the jump `jae`. What happens with a Y **below** zero? Why does one comparison test both ends?

`jae` compares without a sign. −1 is then 4,294,967,295, much larger than any height. So it is refused as well. This trick saves half of all tests, and you find it everywhere in the engine. Chapter 22 told you about it.

Why columns and not rows? In 1993 the processor drew the walls itself, column by column from left to right. The picture lay in the memory exactly in this order, so it was in the cache. **The format of the data follows the way in which they are used.**

### Textures

Walls are large. Many walls look nearly the same: the same stone, but here with a lamp and there with a pipe. So a texture isn’t a picture at all. It is a **recipe**: “Take a canvas with 128 × 128. Put patch 17 at (0, 0). Put patch 203 at (64, 32).”

![Figure](img/WEEK080-FIG02.svg)

*One recipe, or another one. The two patches are saved only once.*

The recipes stand in the lump `TEXTURE2`, and the names of the patches in `PNAMES`. OTEX has 3,052 textures. The wall that you see above is made of four patches. So `Paint_Wall` finds the recipe and calls `Paint_Patch` for every line of it:

**`engine/picture.asm`**

```nasm
.Paint_Wall_Next:
  test      r12d, r12d                                          ; are there more patches?
  jz        .Paint_Wall_Good                                    ; branch if not
  movzx     ecx, word [rbx+4]                                   ; load the number of the patch
  call      Find_Patch                                          ; find it
  test      rax, rax                                            ; is it there?
  jz        .Paint_Wall_Skip                                    ; branch if not
  mov       rcx, rax                                            ; load its address
  movsx     edx, word [rbx]                                     ; load X with its sign
  movsx     r8d, word [rbx+2]                                   ; load Y with its sign
  call      Paint_Patch                                         ; paint it
.Paint_Wall_Skip:
  add       rbx, 10                                             ; go to the next patch
  dec       r12d                                                ; one less to do
  jmp       .Paint_Wall_Next                                    ; repeat
```

---

## Part 4: On to the card

The graphics card has its own memory. `rlLoadTexture` copies the canvas there and gives back a number. From then on we only say: “Draw with number 12.” We keep that number together with the size in a struct:

**`engine/engine.inc`**

```nasm
struc Picture                                                   ; a picture on the card, 32 bytes
.name:
  resq      1                                                   ; name, eight letters in one number
.card:
  resd      1                                                   ; its number on the graphics card
.width:
  resd      1                                                   ; width in points
.height:
  resd      1                                                   ; height in points
.left:
  resd      1                                                   ; points left of the middle
.top:
  resd      1                                                   ; points above the feet
.pad:
  resd      1                                                   ; fills up to 32 bytes
endstruc
```

A map uses the same wall hundreds of times. So `Get_Picture` looks first: do we have it already? Only a new one is painted and sent. A table that remembers finished work is called a cache, just like the one in the processor.

`Get_Picture` works for all three kinds. It gets the function that can paint them as its second value, a function pointer again:

**`engine/picture.asm`**

```nasm
.Get_Wall_Jump:
  lea       rdx, [Paint_Wall]                                   ; this function can paint it
  jmp       Get_Picture                                         ; its ret goes to our caller
```

### When something is missing

Suppose somebody misspells a name in the editor. What should the engine do? Crash? Draw nothing? Then you would search for a long time. No: it draws something that nobody can miss.

![missing](missing.png)

*If you see this in your game, a name is wrong or a WAD is missing.*

**A good program makes mistakes visible.** It doesn’t hide them.

---

## Part 5: The code of this lesson

**`engine/picture.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Find_Lump                                                ; finds a lump by its name
extern memset                                                   ; fills memory with one byte
extern Pack_Name                                                ; packs a name into one number
extern rlLoadTexture                                            ; sends a picture to the card
extern Sector_List                                              ; all rooms of the map
extern Side_List                                                ; all sides of the map

global Picture_Count                                            ; number of pictures so far
global Canvas                                                   ; here a picture is painted
global Canvas_Width                                             ; width of the canvas in points
global Canvas_Height                                            ; height of the canvas in points
global Pictures                                                 ; table with all pictures
global Load_Colors                                              ; loads the 256 colors of the game
global Clear_Canvas                                             ; prepares the canvas for a picture
global Paint_Patch                                              ; paints a patch on the canvas
global Get_Flat                                                 ; gets a picture for floors
global Get_Wall                                                 ; gets a picture for walls
global Get_Sprite                                               ; gets a picture of a thing
global Load_Pictures                                            ; loads all pictures of the map

CANVAS_SIZE                   equ 512                           ; largest width and height
MOST_PICTURES                 equ 1024                          ; room in the table of pictures

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_Colors:
  dq        "PLAYPAL"                                           ; lump with the 256 colors
Name_Lists:
  dq        "TEXTURE2"                                          ; lump that says how walls are made
Name_Parts:
  dq        "PNAMES"                                            ; lump with the names of patches
Name_None:
  dq        "-"                                                 ; this name means no picture
Picture_Count:
  dd        1                                                   ; number 0 means no picture

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Colors:
  resd      256                                                 ; all colors, four bytes each
Canvas:
  resd      CANVAS_SIZE*CANVAS_SIZE                             ; one color for each point
Canvas_Width:
  resd      1                                                   ; number of points
Canvas_Height:
  resd      1                                                   ; number of points
Pictures:
  resb      MOST_PICTURES*Picture_size                          ; room for all of them

Middle:
  resd      2                                                   ; points left and above the feet

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads the 256 colors of the game.
;
; @details Three bytes become four. The last one says that it is not clear.
;
; @param   None
; @retval  eax  1 if it worked, else 0
;
Load_Colors:
.Load_Colors_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rcx, [Name_Colors]                                  ; load the name
  call      Find_Lump                                           ; find the lump
  test      rax, rax                                            ; is it there?
  jz        .Load_Colors_Pop_Registers                          ; branch if not, eax is 0
  mov       r10, [rax+Lump.address]                             ; load address of the bytes
  lea       r11, [Colors]                                       ; load address of our table
  xor       ecx, ecx                                            ; begin with color 0
.Load_Colors_Next:
  movzx     eax, byte [r10+2]                                   ; load blue
  shl       eax, 8                                              ; make room
  mov       al, [r10+1]                                         ; load green
  shl       eax, 8                                              ; make room
  mov       al, [r10]                                           ; load red
  or        eax, 0xFF000000                                     ; it is not clear
  mov       [r11+rcx*4], eax                                    ; store the color
  add       r10, 3                                              ; go to the next color
  inc       ecx                                                 ; count it
  cmp       ecx, 256                                            ; compare with the number of colors
  jb        .Load_Colors_Next                                   ; repeat for all
  mov       eax, 1                                              ; it worked
.Load_Colors_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Prepares the canvas for a picture.
;
; @details All points are clear at first, like glass.
;
; @param   ecx  width
; @param   edx  height
; @retval  eax  1 if it fits, else 0
;
Clear_Canvas:
.Clear_Canvas_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xor       eax, eax                                            ; expect that it is too large
  cmp       ecx, CANVAS_SIZE                                    ; compare the width
  ja        .Clear_Canvas_Pop_Registers                         ; branch if it is too wide
  cmp       edx, CANVAS_SIZE                                    ; compare the height
  ja        .Clear_Canvas_Pop_Registers                         ; branch if it is too high
  mov       [Canvas_Width], ecx                                 ; store the width
  mov       [Canvas_Height], edx                                ; store the height
  imul      ecx, edx                                            ; number of points
  shl       ecx, 2                                              ; number of bytes
  mov       r8d, ecx                                            ; it is the third value
  lea       rcx, [Canvas]                                       ; load address of the canvas
  xor       edx, edx                                            ; fill it with zeros
  call      memset                                              ; clear it
  mov       eax, 1                                              ; it fits
.Clear_Canvas_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Paints one column of a patch.
;
; @details It is made of posts. Between them the patch is clear.
;
; @param   rcx  address of the first post
; @param   edx  X on the canvas
; @param   r8d  Y of the patch on the canvas
; @retval  None
;
Paint_Column:
.Paint_Column_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10, rcx                                            ; address of the post
  mov       ebx, r8d                                            ; Y of the patch
  mov       r12d, edx                                           ; X on the canvas
  lea       r11, [Colors]                                       ; load address of the colors
.Paint_Column_Post:
  movzx     eax, byte [r10]                                     ; load where the post begins
  cmp       eax, 255                                            ; does it mean the end?
  je        .Paint_Column_Pop_Registers                         ; branch if it does
  movzx     ecx, byte [r10+1]                                   ; load the number of its points
  add       r10, 3                                              ; the points come after 3 bytes
  add       eax, ebx                                            ; Y on the canvas
.Paint_Column_Point:
  test      ecx, ecx                                            ; are there more points?
  jz        .Paint_Column_Next                                  ; branch if not
  cmp       eax, [Canvas_Height]                                ; is it on the canvas?
  jae       .Paint_Column_Skip                                  ; branch if not, also below 0
  mov       edx, eax                                            ; copy Y
  imul      edx, [Canvas_Width]                                 ; points in the rows above
  add       edx, r12d                                           ; number of this point
  movzx     r8d, byte [r10]                                     ; load the number of the color
  mov       r8d, [r11+r8*4]                                     ; load the color
  lea       r9, [Canvas]                                        ; load address of the canvas
  mov       [r9+rdx*4], r8d                                     ; paint the point
.Paint_Column_Skip:
  inc       eax                                                 ; one point down
  inc       r10                                                 ; go to the next color
  dec       ecx                                                 ; one less to do
  jmp       .Paint_Column_Point                                 ; repeat
.Paint_Column_Next:
  inc       r10                                                 ; the byte after them means nothing
  jmp       .Paint_Column_Post                                  ; next post
.Paint_Column_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Paints a patch on the canvas.
;
; @details What does not fit on the canvas is left out.
;
; @param   rcx  address of the patch
; @param   edx  X on the canvas
; @param   r8d  Y on the canvas
; @retval  None
;
Paint_Patch:
.Paint_Patch_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the patch
  mov       r12d, edx                                           ; keep X
  mov       r13d, r8d                                           ; keep Y
  movzx     r14d, word [rbx]                                    ; load the number of columns
  xor       r15d, r15d                                          ; begin with column 0
.Paint_Patch_Next:
  cmp       r15d, r14d                                          ; compare with their number
  jae       .Paint_Patch_Pop_Registers                          ; branch if all are done
  lea       eax, [r12+r15]                                      ; X of this column
  cmp       eax, [Canvas_Width]                                 ; is it on the canvas?
  jae       .Paint_Patch_Skip                                   ; branch if not, also below 0
  mov       edx, eax                                            ; load X
  mov       eax, [rbx+8+r15*4]                                  ; where does the column begin?
  lea       rcx, [rbx+rax]                                      ; load its address
  mov       r8d, r13d                                           ; load Y
  call      Paint_Column                                        ; paint it
.Paint_Patch_Skip:
  inc       r15d                                                ; go to the next column
  jmp       .Paint_Patch_Next                                   ; repeat
.Paint_Patch_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Paints a picture for floors.
;
; @details It is 64 times 64 numbers of colors, nothing else.
;
; @param   rcx  name, packed
; @retval  eax  1 if it worked, else 0
;
Paint_Flat:
.Paint_Flat_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  call      Find_Lump                                           ; find the lump
  test      rax, rax                                            ; is it there?
  jz        .Paint_Flat_Pop_Registers                           ; branch if not, eax is 0
  cmp       dword [rax+Lump.size], 4096                         ; is it 64 times 64?
  jb        .Paint_Flat_Bad                                     ; branch if it is too small
  mov       rbx, [rax+Lump.address]                             ; keep the address
  mov       ecx, 64                                             ; load the width
  mov       edx, 64                                             ; load the height
  call      Clear_Canvas                                        ; prepare the canvas
  lea       r10, [Canvas]                                       ; load address of the canvas
  lea       r11, [Colors]                                       ; load address of the colors
  xor       ecx, ecx                                            ; begin with point 0
.Paint_Flat_Next:
  movzx     eax, byte [rbx+rcx]                                 ; load the number of the color
  mov       eax, [r11+rax*4]                                    ; load the color
  mov       [r10+rcx*4], eax                                    ; paint the point
  inc       ecx                                                 ; go to the next point
  cmp       ecx, 4096                                           ; compare with the number of points
  jb        .Paint_Flat_Next                                    ; repeat for all
  mov       eax, 1                                              ; it worked
  jmp       .Paint_Flat_Pop_Registers                           ; done
.Paint_Flat_Bad:
  xor       eax, eax                                            ; it did not work
.Paint_Flat_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds out how a wall picture is made.
;
; @details The lump begins with the places of all entries.
;
; @param   rcx  name, packed
; @retval  rax  address of the entry, or 0
;
Find_Wall:
.Find_Wall_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12, rcx                                            ; keep the name
  mov       rcx, [Name_Lists]                                   ; load the name of the lump
  call      Find_Lump                                           ; find it
  test      rax, rax                                            ; is it there?
  jz        .Find_Wall_Pop_Registers                            ; branch if not
  mov       rbx, [rax+Lump.address]                             ; keep the address
  mov       r13d, [rbx]                                         ; load the number of entries
  xor       r14d, r14d                                          ; begin with entry 0
.Find_Wall_Next:
  cmp       r14d, r13d                                          ; compare with the number
  jae       .Find_Wall_None                                     ; branch if all were wrong
  mov       eax, [rbx+4+r14*4]                                  ; load the place of the entry
  lea       rcx, [rbx+rax]                                      ; load its address
  call      Pack_Name                                           ; its name comes first
  inc       r14d                                                ; go to the next one
  cmp       rax, r12                                            ; is it this name?
  jne       .Find_Wall_Next                                     ; repeat if not
  mov       eax, [rbx+r14*4]                                    ; load the place of the entry
  add       rax, rbx                                            ; load its address
  jmp       .Find_Wall_Pop_Registers                            ; done
.Find_Wall_None:
  xor       eax, eax                                            ; there is no such picture
.Find_Wall_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds a patch by its number.
;
; @details The list of names begins after four bytes.
;
; @param   ecx  number
; @retval  rax  address of its bytes, or 0
;
Find_Patch:
.Find_Patch_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       rcx, [Name_Parts]                                   ; load the name of the list
  call      Find_Lump                                           ; find it
  test      rax, rax                                            ; is it there?
  jz        .Find_Patch_Pop_Registers                           ; branch if not
  mov       rax, [rax+Lump.address]                             ; load its address
  lea       rcx, [rax+4+rbx*8]                                  ; load address of the name
  call      Pack_Name                                           ; make it one number
  mov       rcx, rax                                            ; load it
  call      Find_Lump                                           ; find the patch
  test      rax, rax                                            ; is it there?
  jz        .Find_Patch_Pop_Registers                           ; branch if not
  mov       rax, [rax+Lump.address]                             ; load its address
.Find_Patch_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Paints a picture for walls.
;
; @details It is put together from one or more patches.
;
; @param   rcx  name, packed
; @retval  eax  1 if it worked, else 0
;
Paint_Wall:
.Paint_Wall_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Find_Wall                                           ; how is it made?
  mov       rbx, rax                                            ; keep the entry
  test      rax, rax                                            ; is it there?
  jz        .Paint_Wall_Pop_Registers                           ; branch if not, eax is 0
  movzx     ecx, word [rbx+12]                                  ; load the width
  movzx     edx, word [rbx+14]                                  ; load the height
  call      Clear_Canvas                                        ; prepare the canvas
  test      eax, eax                                            ; does it fit?
  jz        .Paint_Wall_Pop_Registers                           ; branch if not
  movzx     r12d, word [rbx+20]                                 ; load the number of patches
  add       rbx, 22                                             ; go to the first one
.Paint_Wall_Next:
  test      r12d, r12d                                          ; are there more patches?
  jz        .Paint_Wall_Good                                    ; branch if not
  movzx     ecx, word [rbx+4]                                   ; load the number of the patch
  call      Find_Patch                                          ; find it
  test      rax, rax                                            ; is it there?
  jz        .Paint_Wall_Skip                                    ; branch if not
  mov       rcx, rax                                            ; load its address
  movsx     edx, word [rbx]                                     ; load X with its sign
  movsx     r8d, word [rbx+2]                                   ; load Y with its sign
  call      Paint_Patch                                         ; paint it
.Paint_Wall_Skip:
  add       rbx, 10                                             ; go to the next patch
  dec       r12d                                                ; one less to do
  jmp       .Paint_Wall_Next                                    ; repeat
.Paint_Wall_Good:
  mov       eax, 1                                              ; it worked
.Paint_Wall_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Paints a picture that stands for itself.
;
; @details A sprite is a single patch.
;
; @param   rcx  name, packed
; @retval  eax  1 if it worked, else 0
;
Paint_Sprite:
.Paint_Sprite_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  call      Find_Lump                                           ; find the lump
  test      rax, rax                                            ; is it there?
  jz        .Paint_Sprite_Pop_Registers                         ; branch if not, eax is 0
  mov       rbx, [rax+Lump.address]                             ; keep the address
  movzx     ecx, word [rbx]                                     ; load the width
  movzx     edx, word [rbx+2]                                   ; load the height
  call      Clear_Canvas                                        ; prepare the canvas
  test      eax, eax                                            ; does it fit?
  jz        .Paint_Sprite_Pop_Registers                         ; branch if not
  mov       rcx, rbx                                            ; load the patch
  xor       edx, edx                                            ; at the left edge
  xor       r8d, r8d                                            ; at the top
  call      Paint_Patch                                         ; paint it
  movsx     eax, word [rbx+4]                                   ; load the points to the left
  movsx     edx, word [rbx+6]                                   ; load the points above the feet
  shl       rdx, 32                                             ; into the upper half
  mov       eax, eax                                            ; the lower half stays
  or        rax, rdx                                            ; both in one number
  mov       [Middle], rax                                       ; keep them for Send_Canvas
  mov       eax, 1                                              ; it worked
.Paint_Sprite_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Paints a picture that nobody can miss.
;
; @details It shows that a name is wrong or that a WAD is missing.
;
; @param   None
; @retval  None
;
Paint_Fault:
.Paint_Fault_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 64                                             ; load the width
  mov       edx, 64                                             ; load the height
  call      Clear_Canvas                                        ; prepare the canvas
  lea       r10, [Canvas]                                       ; load address of the canvas
  xor       ecx, ecx                                            ; begin with point 0
.Paint_Fault_Next:
  mov       eax, ecx                                            ; copy the number of the point
  shr       eax, 6                                              ; its row
  xor       eax, ecx                                            ; row and column together
  mov       edx, RED                                            ; load one color
  mov       r11d, BLACK                                         ; load the other one
  test      eax, 8                                              ; which box of the board is it?
  cmovz     edx, r11d                                           ; take the other color
  mov       [r10+rcx*4], edx                                    ; paint the point
  inc       ecx                                                 ; go to the next point
  cmp       ecx, 4096                                           ; compare with the number of points
  jb        .Paint_Fault_Next                                   ; repeat for all
.Paint_Fault_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Sends the canvas to the graphics card.
;
; @details The card gives the picture a number of its own.
;
; @param   rcx  name, packed
; @retval  eax  number of the picture
;
Send_Canvas:
.Send_Canvas_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  mov       ebx, [Picture_Count]                                ; load the number of the next one
  cmp       ebx, MOST_PICTURES                                  ; compare with the room
  jae       .Send_Canvas_Full                                   ; branch if the table is full
  inc       dword [Picture_Count]                               ; one more picture
  shl       rbx, 5                                              ; 32 bytes for each
  lea       r10, [Pictures]                                     ; load address of the table
  add       rbx, r10                                            ; address of this entry
  mov       [rbx+Picture.name], rcx                             ; store the name
  mov       rax, [Middle]                                       ; load both places
  mov       [rbx+Picture.left], rax                             ; store them
  mov       edx, [Canvas_Width]                                 ; load the width
  mov       [rbx+Picture.width], edx                            ; store it
  mov       r8d, [Canvas_Height]                                ; load the height
  mov       [rbx+Picture.height], r8d                           ; store it
  lea       rcx, [Canvas]                                       ; load address of the points
  mov       r9d, 7                                              ; four bytes for each point
  mov       dword [rsp+32], 1                                   ; only this size
  call      rlLoadTexture                                       ; send it
  mov       [rbx+Picture.card], eax                             ; store the number of the card
  mov       eax, [Picture_Count]                                ; load the number behind it
  dec       eax                                                 ; this is ours
  jmp       .Send_Canvas_Pop_Registers                          ; done
.Send_Canvas_Full:
  xor       eax, eax                                            ; no picture
.Send_Canvas_Pop_Registers:
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Looks if we have a picture already.
;
; @details Each picture goes to the card only once.
;
; @param   rcx  name, packed
; @retval  eax  number of the picture, or 0
;
Look_Up:
.Look_Up_Start:
  mov       eax, [Picture_Count]                                ; begin behind the last one
  mov       r10d, eax                                           ; copy the number
  shl       r10, 5                                              ; 32 bytes for each
  lea       r11, [Pictures]                                     ; load address of the table
  add       r10, r11                                            ; address behind the last one
.Look_Up_Next:
  sub       r10, Picture_size                                   ; go one entry back
  dec       eax                                                 ; and one number
  jz        .Look_Up_Done                                       ; branch if there is none
  cmp       [r10+Picture.name], rcx                             ; is it this name?
  jne       .Look_Up_Next                                       ; repeat if not
.Look_Up_Done:
  ret                                                           ; return to caller

;
; @brief   Gets a picture, new or from before.
;
; @details The second value is the function that can paint it.
;
; @param   rcx  name, packed
; @param   rdx  address of the function
; @retval  eax  number of the picture
;
Get_Picture:
.Get_Picture_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  mov       r12, rdx                                            ; keep the function
  xor       eax, eax                                            ; expect no picture
  test      rbx, rbx                                            ; is there a name?
  jz        .Get_Picture_Pop_Registers                          ; branch if not
  cmp       rbx, [Name_None]                                    ; does it mean no picture?
  je        .Get_Picture_Pop_Registers                          ; branch if it does
  call      Look_Up                                             ; do we have it already?
  test      eax, eax                                            ; is there a number?
  jnz       .Get_Picture_Pop_Registers                          ; branch if there is
  mov       [Middle], rax                                       ; no places yet, rax is 0
  mov       rcx, rbx                                            ; load the name
  call      r12                                                 ; paint it
  test      eax, eax                                            ; did it work?
  jnz       .Get_Picture_Send                                   ; branch if it did
  call      Paint_Fault                                         ; everybody should see it
.Get_Picture_Send:
  mov       rcx, rbx                                            ; load the name
  call      Send_Canvas                                         ; send it to the card
.Get_Picture_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Gets a picture for floors.
;
; @details The names of floors are not the names of walls.
;
; @param   rcx  name, packed
; @retval  eax  number of the picture
;
Get_Flat:
.Get_Flat_Jump:
  lea       rdx, [Paint_Flat]                                   ; this function can paint it
  jmp       Get_Picture                                         ; its ret goes to our caller

;
; @brief   Gets a picture for walls.
;
; @details It comes from the list TEXTURE2.
;
; @param   rcx  name, packed
; @retval  eax  number of the picture
;
Get_Wall:
.Get_Wall_Jump:
  lea       rdx, [Paint_Wall]                                   ; this function can paint it
  jmp       Get_Picture                                         ; its ret goes to our caller

;
; @brief   Gets a picture of a thing.
;
; @details It comes from a single patch.
;
; @param   rcx  name, packed
; @retval  eax  number of the picture
;
Get_Sprite:
.Get_Sprite_Jump:
  lea       rdx, [Paint_Sprite]                                 ; this function can paint it
  jmp       Get_Picture                                         ; its ret goes to our caller

;
; @brief   Loads all pictures of the map.
;
; @details Then every room and every side knows its numbers.
;
; @param   None
; @retval  None
;
Load_Pictures:
.Load_Pictures_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, [Sector_List+List.items]                       ; begin with the first room
  mov       r12d, [Sector_List+List.count]                      ; load the number of rooms
.Load_Pictures_Room:
  mov       rcx, [rbx+Sector.floor_name]                        ; load the name on the floor
  call      Get_Flat                                            ; get the picture
  mov       [rbx+Sector.floor_picture], eax                     ; store its number
  mov       rcx, [rbx+Sector.ceiling_name]                      ; load the name on the ceiling
  call      Get_Flat                                            ; get the picture
  mov       [rbx+Sector.ceiling_picture], eax                   ; store its number
  add       rbx, Sector_size                                    ; go to the next room
  dec       r12d                                                ; one less to do
  jnz       .Load_Pictures_Room                                 ; repeat for all
  mov       rbx, [Side_List+List.items]                         ; begin with the first side
  mov       r12d, [Side_List+List.count]                        ; load the number of sides
.Load_Pictures_Side:
  mov       rcx, [rbx+Side.upper_name]                          ; load the name above
  call      Get_Wall                                            ; get the picture
  mov       [rbx+Side.upper], eax                               ; store its number
  mov       rcx, [rbx+Side.lower_name]                          ; load the name below
  call      Get_Wall                                            ; get the picture
  mov       [rbx+Side.lower], eax                               ; store its number
  mov       rcx, [rbx+Side.middle_name]                         ; load the name in the middle
  call      Get_Wall                                            ; get the picture
  mov       [rbx+Side.middle], eax                              ; store its number
  add       rbx, Side_size                                      ; go to the next side
  dec       r12d                                                ; one less to do
  jnz       .Load_Pictures_Side                                 ; repeat for all
.Load_Pictures_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
```

The program that shows a picture point by point:

**`WEEK080/canvas.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Canvas                                                   ; here a picture is painted
extern Canvas_Height                                            ; height of the canvas in points
extern Canvas_Width                                             ; width of the canvas in points
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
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
  db        "Canvas", 0                                         ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "OSPRTA40"                                          ; its name

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws every point of the canvas as a box.
;
; @details This picture is put together from four patches.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rcx, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; paint it on the canvas
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin with point 0
.main_Point:
  lea       r10, [Canvas]                                       ; load address of the canvas
  mov       eax, [r10+rbx*4]                                    ; load the color of the point
  mov       [rsp+32], eax                                       ; the color is place 5
  mov       eax, ebx                                            ; copy the number of the point
  xor       edx, edx                                            ; div needs edx
  div       dword [Canvas_Width]                                ; row in eax, column in edx
  mov       r10d, edx                                           ; keep the column
  imul      edx, eax, 3                                         ; Y of the box
  imul      ecx, r10d, 3                                        ; X of the box
  mov       r8d, 3                                              ; load the width
  mov       r9d, 3                                              ; load the height
  call      DrawRectangle                                       ; draw the point as a box
  inc       ebx                                                 ; go to the next point
  mov       eax, [Canvas_Width]                                 ; load the width
  imul      eax, [Canvas_Height]                                ; number of all points
  cmp       ebx, eax                                            ; compare with it
  jb        .main_Point                                         ; repeat for all
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Change the name to `OTECHA02` or `ODOORE01`. How large are these pictures?
> 2. Which color has the number 176? Count rows and columns in `colors.asm`.
> 3. Take `rlLoadTexture` in your thoughts: which numbers does it need, and why each of them?

---

## Part 6: Common mistakes

- **Row and column are swapped.** The picture falls into slanted stripes.
- **The byte behind each post is forgotten.** After the first post, everything is shifted by one.
- **Red and blue are swapped.** In memory red comes first, but in the register it is the lowest byte, so in hex it stands on the **right**.
- **A picture is loaded before the window is open.** Then there is no card yet that could take it.
- **A patch hangs over the edge.** That is allowed, and it happens often. What doesn’t fit must be left out, not painted into the next row.

See every line of the programs of this chapter at work in [WEEK080a.md](WEEK080a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Calculate

How many bytes does a picture with 128 × 128 points need **a)** with four bytes for each point? **b)** with numbers of colors? **c)** How large is the palette itself? From how many pictures on is the palette worth it?

### 2. Read a column

A column of a patch has these bytes: `00 02 00 05 06 00 04 01 00 09 00 FF`. In which rows are points, and which colors do they have? Which rows stay clear, if the patch is 6 points high?

### 3. Write a column

Now the other way around: rows 2, 3 and 4 have the colors `10`, `11` and `12` (hex). Write down all bytes of the column.

### 4. Be the repair shop

`broken.asm` should show an enemy. Instead you see this:

![broken](broken.png)

*Somewhere in there is an enemy.*

The picture is 38 points wide and 58 high, or a similar size. Which division is wrong?

### 5. An enemy

Write `sprite.asm`. It shows the picture `TROOA1` with `Get_Sprite`, six times as large. Then try `TROOA2A8`, `TROOE1` and `SARGA1`. What could the letter and the digit at the end mean?

![sprite](sprite.png)

![gray](gray.png)

*Task 5, and the same enemy in task 6.*

### 6. Black and white

Write `gray.asm`. Before the canvas is shown, every point gets one gray: the middle of red, green and blue. Go through the canvas and change three bytes of each point. Leave the fourth one alone. Why?

### 7. Ghosts

Make `ghost.asm` from `gray.asm`: only every second point is visible, like on a chessboard. Which byte must become 0? In 1993 this was a common trick for shadows.

### 8. For the game

Write `pattern.asm`, a picture that nobody has painted. The green of a point is (row xor column) × 2. Then invent your own formulas with `and`, `or`, `add` and `imul`. You can make thousands of textures without a single file. Keep the best one: in the next chapter it goes on the walls.

![pattern](pattern.png)

*128 rows, 128 columns and one `xor`.*

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. What is a palette?
2. What is the difference between black and clear?
3. What is a post, and how do you know that a column ends?
4. What is a texture in a WAD: a picture or a recipe?
5. Why does the engine keep a table of pictures it has already sent?
6. How can one comparison test “below 0” and “too large” at once?
7. *Chapter 54:* How does `Find_Lump` compare a name?
8. *Chapter 21:* What does `or eax, 0xFF000000` do?
9. *Chapter 10:* Why is it good if data lie in memory in the order in which you use them?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK080`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK080
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: the picture falls into pieces. |
| [canvas.asm](canvas.asm) | Shows a wall picture, painted from its patches. |
| [colors.asm](colors.asm) | Shows the 256 colors of the game. |
| [fixed.asm](fixed.asm) | Solution: a row is as long as the picture is wide. *(solution of an exercise)* |
| [floor.asm](floor.asm) | Solution: shows a picture for floors. *(solution of an exercise)* |
| [ghost.asm](ghost.asm) | A gray picture, only every second point can be seen. *(solution of an exercise)* |
| [gray.asm](gray.asm) | Solution: turns a picture into shades of gray. *(solution of an exercise)* |
| [missing.asm](missing.asm) | Shows what happens if a picture is missing. |
| [pattern.asm](pattern.asm) | Solution: a picture that nobody has painted. *(solution of an exercise)* |
| [sprite.asm](sprite.asm) | Solution: shows a picture of an enemy. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK080a.md](WEEK080a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [56-textures.pdf](../textbook/steps/56-textures.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A pixel is a number in a palette.
2. A picture is stored in columns.
3. Posts `leave` out what is transparent.
4. A wall texture is put together from patches.
5. The card gets red, green, blue and alpha.

---

## Glossary

|                  |                                                        |
| ---------------- | ------------------------------------------------------ |
| **palette**      | A table of colors. Pictures only hold numbers.         |
| **lookup table** | A table that replaces a calculation.                   |
| **flat**         | A picture for floors, always 64 × 64.                  |
| **patch**        | A picture made of columns and posts, with clear parts. |
| **texture**      | A picture for walls, put together from patches.        |
| **sprite**       | A picture of a thing.                                  |
| **cache**        | A store for finished work.                             |

---

## Additional Resources

- [Slides of this week](WEEK080-SLIDES.pdf)
- [Every step in GDB](WEEK080a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/56-textures.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 79](../WEEK079/WEEK079.md) | [All weeks](../README.md#syllabus) | [Week 81](../WEEK081/WEEK081.md)
