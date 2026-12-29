# Week 77: The WAD File: Header, Lumps and Directory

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

- Say how a WAD file is built, byte by byte
- Read the directory of a WAD
- Turn a name into a single number, and compare it at once
- Refuse files that lie to you

This week belongs to **Chapter 54: The WAD file and its lumps** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 76

Last week was about *Projection: What Is Behind Us, a Cube and the Graphics Card*. You should be able to explain these sentences in your own words:

- Things behind the eye must be cut away
- Never divide by a distance of zero
- A cube is eight corners and twelve edges
- The card gets triangles and one matrix

---

Pictures, sounds, maps: a game needs thousands of small pieces. Would you put each one into a file of its own? In 1993, the makers of Doom had a better idea. They put **everything** into one large file and called it WAD. “Where’s All the Data?” is what the letters stand for, they said. More than 30 years later, people still make new WAD files every day. And now your engine learns to read them.

---

## Part 1: Three parts

A WAD file has only three parts:

![Figure](img/WEEK077-FIG01.svg)

*A WAD file from the first to the last byte.*

- A lump is one piece of data: a picture, a sound, the list of all corners of a map. For the WAD it is just bytes. It doesn’t know what is inside.
- The directory is a list of all lumps. Each entry says: here it begins, so long it is, and that is its name.
- The header tells you how many lumps there are, and where the directory begins.

Here are the first 12 bytes of our map, `book.wad`:

| **Place** | **Bytes**     | **Meaning**                         |
| --------- | ------------- | ----------------------------------- |
| 0         | `50 57 41 44` | the letters `PWAD`                  |
| 4         | `0B 00 00 00` | number of lumps: 11                 |
| 8         | `E8 1D 00 00` | the directory begins at place 7,656 |

You know how to read them: the lowest byte comes first. `1DE8` is 7,656. There are two kinds of WAD. An `IWAD` holds a whole game, like Freedoom. A `PWAD` is a *patch*, it only adds or changes something. Your own maps will be PWADs.

Every entry of the directory has 16 bytes:

![Figure](img/WEEK077-FIG02.svg)

*One entry. The next one follows directly behind it.*

You know such things very well. It is an array of structs. So this program can read it with nothing but `Load_File`, a loop and `printf`:

**`WEEK077/header.asm`**

```nasm
  add       r13, rbx                                            ; address of the first entry
.main_Next:
  lea       rcx, [Form_Lump]                                    ; load address of the line
  lea       rdx, [r13+8]                                        ; load address of the name
  mov       r8d, [r13]                                          ; load the place of the lump
  mov       r9d, [r13+4]                                        ; load its size
  call      printf                                              ; show the lump
  add       r13, 16                                             ; go to the next entry
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
```

**`WEEK077/header.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Load_File                                                ; loads a whole file into memory
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Form_Head:
  db        "%.4s with %d lumps, directory at %d", 10, 0        ; first line
Form_Lump:
  db        "%-8.8s  place %5d  size %5d", 10, 0                ; one line for each lump

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows what is in a WAD file.
;
; @details It works with the bytes of the file, without any table.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Load_File                                           ; load all bytes
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  mov       rbx, rax                                            ; keep the address
  mov       r12d, [rbx+4]                                       ; load the number of lumps
  mov       r13d, [rbx+8]                                       ; load the place of the directory
  lea       rcx, [Form_Head]                                    ; load address of the line
  mov       rdx, rbx                                            ; the first four letters
  mov       r8d, r12d                                           ; load the number
  mov       r9d, r13d                                           ; load the place
  call      printf                                              ; show the header
  add       r13, rbx                                            ; address of the first entry
.main_Next:
  lea       rcx, [Form_Lump]                                    ; load address of the line
  lea       rdx, [r13+8]                                        ; load address of the name
  mov       r8d, [r13]                                          ; load the place of the lump
  mov       r9d, [r13+4]                                        ; load its size
  call      printf                                              ; show the lump
  add       r13, 16                                             ; go to the next entry
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 header
Built: header.exe
PS> .\header.exe
PWAD with 11 lumps, directory at 7656
MAP01     place    12  size     0
THINGS    place    12  size   210
LINEDEFS  place   222  size  1050
SIDEDEFS  place  1272  size  2370
VERTEXES  place  3642  size   316
SEGS      place  3958  size  1404
SSECTORS  place  5362  size   136
NODES     place  5498  size   924
SECTORS   place  6422  size   416
REJECT    place  6838  size    32
BLOCKMAP  place  6870  size   786
```

> **Stop and predict**
>
> `MAP01` has the size 0. Why would anyone put a lump without bytes into a file?

It is a **sign**. A lump with the name of a map says: the next ten lumps belong to this map. For there is not only one `THINGS` in a WAD with 32 maps, there are 32 of them. The names alone would not be enough. **The order counts, too.**

And look at the sizes: `THINGS` has 210 bytes. In the next chapter you will learn that one thing needs 10. So 21 things stand on the map, and you know that before you have read a single one.

> **Watch out**
>
> In the form for `printf` there is `%-8.8s`. A name with eight letters, such as `VERTEXES`, has **no zero at its end**. There is no room for it. `%s` would run on into the next entry. `.8` says: at most eight letters. This mistake is as old as WAD files.

---

## Part 2: A name is a number

The engine will search lumps by their name, and very often. In chapter 35 you compared texts letter by letter. But a name in a WAD has never more than eight letters. Eight letters are eight bytes. **Eight bytes fit into one register!** So a whole name can be one number, and one single `cmp` compares it:

**`engine/wad.asm`**

```nasm
.Find_Lump_Next:
  sub       rax, Lump_size                                      ; go one entry back
  cmp       rax, r11                                            ; compare with the first one
  jb        .Find_Lump_None                                     ; branch if we are before it
  cmp       [rax+Lump.name], rcx                                ; is it this name?
  jne       .Find_Lump_Next                                     ; repeat if not
  ret                                                           ; return to caller
```

NASM helps you with this. In an instruction or behind `dq`, a text in quotes is a number:

**`WEEK077/all.asm`**

```nasm
Map_Name:
  dq        "MAP01"                                             ; the name as one number
```

The first letter lies in the lowest byte, as if it had been read from memory. The rest is filled with zeros, exactly as in the WAD.

But names come from people, too. Some write `map01`, others `MAP01`. And in some old WADs there is rubbish behind the zero. `Pack_Name` makes every name clean: small letters become large, and after the first zero there are only zeros.

**`engine/wad.asm`**

```nasm
.Pack_Name_Start:
  xor       eax, eax                                            ; an empty name
  mov       r11d, 8                                             ; a name has eight places
.Pack_Name_Next:
  movzx     r10d, byte [rcx]                                    ; load a letter
  test      r10d, r10d                                          ; is it the end?
  jz        .Pack_Name_Put                                      ; branch if it is, and stay there
  inc       rcx                                                 ; go to the next letter
  cmp       r10d, 'a'                                           ; compare with small a
  jb        .Pack_Name_Put                                      ; branch if it is before it
  cmp       r10d, 'z'                                           ; compare with small z
  ja        .Pack_Name_Put                                      ; branch if it is behind it
  sub       r10d, 32                                            ; make it a large letter
.Pack_Name_Put:
  shr       rax, 8                                              ; all letters move one byte down
  shl       r10, 56                                             ; move the letter to the top
  or        rax, r10                                            ; put it into the name
  dec       r11d                                                ; one place less to fill
  jnz       .Pack_Name_Next                                     ; repeat for all eight
  ret                                                           ; return to caller
```

Look at `.Pack_Name_Put`. All letters move down by one byte, and the new one comes in at the top. After eight rounds the first letter has arrived at the bottom. When the text ends, the loop doesn’t stop. It goes on putting in zeros, but it doesn’t move to the next letter any more.

---

## Part 3: The table of all lumps

Our game uses three WADs at the same time. So `Add_Wad` puts all lumps of every file into **one** table:

**`engine/engine.inc`**

```nasm
struc Lump                                                      ; an entry of a WAD, 24 bytes
.name:
  resq      1                                                   ; name, eight letters in one number
.address:
  resq      1                                                   ; where its bytes are
.size:
  resd      1                                                   ; number of bytes
.pad:
  resd      1                                                   ; fills up to 24 bytes
endstruc
```

What if two files have a lump with the same name? Freedoom has a map called `MAP01`, and so has `book.wad`. Then we want ours. So `Find_Lump` **searches from the end**, and the file that was loaded last wins:

**`WEEK077/all.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Find_Lump                                                ; finds a lump by its name
extern Lump_Count                                               ; number of lumps in the table
extern Lumps                                                    ; table with all lumps
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Form_Count:
  db        "lumps so far: %d", 10, 0                           ; line after each file
Form_Map:
  db        "MAP01 is entry %d", 10, 0                          ; line for the map
  align     8                                                   ; begin at a multiple of 8
Map_Name:
  dq        "MAP01"                                             ; the name as one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows that the file loaded last wins.
;
; @details Freedoom has a MAP01, too, and the book has another one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [Form_Count]                                   ; load address of the line
  mov       edx, [Lump_Count]                                   ; load the number of lumps
  call      printf                                              ; show it
  mov       rcx, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       edx, eax                                            ; load it
  lea       rcx, [Form_Map]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [Form_Count]                                   ; load address of the line
  mov       edx, [Lump_Count]                                   ; load the number of lumps
  call      printf                                              ; show it
  mov       rcx, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       edx, eax                                            ; load it
  lea       rcx, [Form_Map]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  lea       rcx, [Form_Count]                                   ; load address of the line
  mov       edx, [Lump_Count]                                   ; load the number of lumps
  call      printf                                              ; show it
  mov       rcx, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       edx, eax                                            ; load it
  lea       rcx, [Form_Map]                                     ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 all
Built: all.exe
PS> .\all.exe
lumps so far: 3610
MAP01 is entry 0
lumps so far: 8970
MAP01 is entry 0
lumps so far: 8981
MAP01 is entry 8970
```

This simple rule is the secret of all “mods”. You want another picture for the pistol? Make a small WAD with a lump of the same name and load it last. **You change a game without changing its files.** Tens of thousands of such WADs exist.

---

## Part 4: Never trust a file

A file comes from outside. Maybe a download stopped in the middle. Maybe somebody made it to do harm. Suppose the header says: “The directory begins at place 4,000,000,000.” If you simply add that to an address and read there, the program crashes. This is the good case. In the bad case it reads or changes memory that belongs to something else. Many attacks on computers begin exactly like this, with a file that lies about its size.

You are building the engine of a cyber fighter. So we check everything **before** we use it:

| **Question**                            | **If not, `Add_Wad` gives back 0**       |
| --------------------------------------- | ---------------------------------------- |
| Are there at least 12 bytes?            | Otherwise there isn’t even a header.     |
| Does it begin with `IWAD` or `PWAD`?    | Otherwise it is something else.          |
| Do all lumps fit into our table?        | Otherwise we would write behind its end. |
| Does the directory end inside the file? | Otherwise we would read behind the end.  |
| Does each lump end inside the file?     | The same for every single one.           |

**`engine/wad.asm`**

```nasm
.Add_Wad_Table:
  mov       r12d, [rbx+4]                                       ; number of lumps
  mov       r13d, [rbx+8]                                       ; place of the directory
  mov       eax, r12d                                           ; copy the number
  add       eax, [Lump_Count]                                   ; all lumps together
  cmp       eax, MOST_LUMPS                                     ; compare with the room
  ja        .Add_Wad_Bad                                        ; branch if there are too many
  cmp       r12d, MOST_LUMPS                                    ; compare the number itself
  ja        .Add_Wad_Bad                                        ; branch if it makes no sense
  mov       eax, r12d                                           ; copy the number
  shl       rax, 4                                              ; 16 bytes for each
  add       rax, r13                                            ; end of the directory
  mov       r10d, [File_Size]                                   ; load the size of the file
  cmp       rax, r10                                            ; does the directory fit in?
  ja        .Add_Wad_Bad                                        ; branch if not
  add       r13, rbx                                            ; address of the directory
```

Look at the line `cmp rax, r10`. It compares 64 bits. Why not 32? Place and size together can be larger than 4,294,967,295. With 32 bits the sum would begin again at 0, look small, and pass the test. You remember the **carry** from chapter 17. An attacker remembers it, too.

### The whole file at once

`Load_File` reads the file into one block of memory, with `fopen`, `fseek`, `ftell`, `malloc` and `fread`, as you did in chapter 40. A lump isn’t copied anywhere. In the table there is only its **address** inside of this block. So 9,000 lumps cost 24 bytes each, and finding one costs no reading at all.

---

## Part 5: The code of this lesson

**`engine/wad.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fseek                                                    ; moves the place in a file
extern ftell                                                    ; gives the place in a file
extern malloc                                                   ; gives room on the heap

global Lumps                                                    ; table with all lumps
global Lump_Count                                               ; number of lumps in the table
global File_Size                                                ; bytes of the last file
global Load_File                                                ; loads a whole file into memory
global Pack_Name                                                ; packs a name into one number
global Add_Wad                                                  ; loads a WAD file with all lumps
global Find_Lump                                                ; finds a lump by its name

MOST_LUMPS                    equ 16384                         ; room in the table of lumps

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Read_Binary:
  db        "rb", 0                                             ; read bytes, not text

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Lumps:
  resb      MOST_LUMPS*Lump_size                                ; table with all lumps
Lump_Count:
  resd      1                                                   ; number of lumps in the table
File_Size:
  resd      1                                                   ; number of bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads a whole file into memory.
;
; @details The number of its bytes is in File_Size.
;
; @param   rcx  name of the file
; @retval  rax  address of the bytes, or 0
;
Load_File:
.Load_File_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rdx, [Read_Binary]                                  ; load address of the mode
  call      fopen                                               ; open the file
  test      rax, rax                                            ; is it there?
  jz        .Load_File_Pop_Registers                            ; branch if not, rax is 0
  mov       rbx, rax                                            ; keep the file
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; 0 bytes from the place in r8d
  mov       r8d, 2                                              ; the end of the file
  call      fseek                                               ; go to the end
  mov       rcx, rbx                                            ; load the file
  call      ftell                                               ; which place is that?
  mov       [File_Size], eax                                    ; it is the number of bytes
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; 0 bytes from the place in r8d
  xor       r8d, r8d                                            ; the start of the file
  call      fseek                                               ; go back to the start
  mov       ecx, [File_Size]                                    ; load the number of bytes
  add       rcx, 1                                              ; malloc should never get 0
  call      malloc                                              ; get room for them
  mov       r12, rax                                            ; keep the address
  test      rax, rax                                            ; is there room?
  jz        .Load_File_Close                                    ; branch if not
  mov       rcx, r12                                            ; load address of the room
  mov       edx, 1                                              ; one byte each
  mov       r8d, [File_Size]                                    ; load the number of bytes
  mov       r9, rbx                                             ; load the file
  call      fread                                               ; read all of them
.Load_File_Close:
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  mov       rax, r12                                            ; load the result
.Load_File_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Packs a name into one number.
;
; @details Small letters become large. After the end there are zeros.
;
; @param   rcx  address of at most eight letters
; @retval  rax  the name
;
Pack_Name:
.Pack_Name_Start:
  xor       eax, eax                                            ; an empty name
  mov       r11d, 8                                             ; a name has eight places
.Pack_Name_Next:
  movzx     r10d, byte [rcx]                                    ; load a letter
  test      r10d, r10d                                          ; is it the end?
  jz        .Pack_Name_Put                                      ; branch if it is, and stay there
  inc       rcx                                                 ; go to the next letter
  cmp       r10d, 'a'                                           ; compare with small a
  jb        .Pack_Name_Put                                      ; branch if it is before it
  cmp       r10d, 'z'                                           ; compare with small z
  ja        .Pack_Name_Put                                      ; branch if it is behind it
  sub       r10d, 32                                            ; make it a large letter
.Pack_Name_Put:
  shr       rax, 8                                              ; all letters move one byte down
  shl       r10, 56                                             ; move the letter to the top
  or        rax, r10                                            ; put it into the name
  dec       r11d                                                ; one place less to fill
  jnz       .Pack_Name_Next                                     ; repeat for all eight
  ret                                                           ; return to caller

;
; @brief   Loads a WAD file with all lumps.
;
; @details A file that lies about its size is refused.
;
; @param   rcx  name of the file
; @retval  eax  1 if it worked, else 0
;
Add_Wad:
.Add_Wad_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Load_File                                           ; load all bytes
  mov       rbx, rax                                            ; keep the address
  test      rax, rax                                            ; is it there?
  jz        .Add_Wad_Bad                                        ; branch if not
  cmp       dword [File_Size], 12                               ; is there room for a header?
  jb        .Add_Wad_Bad                                        ; branch if not
  cmp       dword [rbx], 'IWAD'                                 ; is it a WAD of a whole game?
  je        .Add_Wad_Table                                      ; branch if it is
  cmp       dword [rbx], 'PWAD'                                 ; is it a WAD that adds something?
  jne       .Add_Wad_Bad                                        ; branch if it is no WAD at all
.Add_Wad_Table:
  mov       r12d, [rbx+4]                                       ; number of lumps
  mov       r13d, [rbx+8]                                       ; place of the directory
  mov       eax, r12d                                           ; copy the number
  add       eax, [Lump_Count]                                   ; all lumps together
  cmp       eax, MOST_LUMPS                                     ; compare with the room
  ja        .Add_Wad_Bad                                        ; branch if there are too many
  cmp       r12d, MOST_LUMPS                                    ; compare the number itself
  ja        .Add_Wad_Bad                                        ; branch if it makes no sense
  mov       eax, r12d                                           ; copy the number
  shl       rax, 4                                              ; 16 bytes for each
  add       rax, r13                                            ; end of the directory
  mov       r10d, [File_Size]                                   ; load the size of the file
  cmp       rax, r10                                            ; does the directory fit in?
  ja        .Add_Wad_Bad                                        ; branch if not
  add       r13, rbx                                            ; address of the directory
.Add_Wad_Next:
  test      r12d, r12d                                          ; are there more lumps?
  jz        .Add_Wad_Good                                       ; branch if not
  mov       eax, [r13]                                          ; place of the lump
  mov       r10d, [r13+4]                                       ; its size
  add       r10, rax                                            ; its end
  mov       r11d, [File_Size]                                   ; load the size of the file
  cmp       r10, r11                                            ; does it fit in?
  ja        .Add_Wad_Bad                                        ; branch if not
  imul      r14d, [Lump_Count], Lump_size                       ; bytes before the next entry
  lea       r10, [Lumps]                                        ; load address of the table
  add       r14, r10                                            ; address of the next entry
  add       rax, rbx                                            ; address of the bytes
  mov       [r14+Lump.address], rax                             ; store it
  mov       eax, [r13+4]                                        ; load the size
  mov       [r14+Lump.size], eax                                ; store it
  lea       rcx, [r13+8]                                        ; load address of the name
  call      Pack_Name                                           ; make it one number
  mov       [r14+Lump.name], rax                                ; store it
  inc       dword [Lump_Count]                                  ; one more lump
  add       r13, 16                                             ; go to the next one
  dec       r12d                                                ; one less to do
  jmp       .Add_Wad_Next                                       ; repeat
.Add_Wad_Good:
  mov       eax, 1                                              ; it worked
  jmp       .Add_Wad_Pop_Registers                              ; done
.Add_Wad_Bad:
  xor       eax, eax                                            ; it did not work
.Add_Wad_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds a lump by its name.
;
; @details It searches from the end, so the file loaded last wins.
;
; @param   rcx  name, packed into one number
; @retval  rax  address of its entry, or 0
;
Find_Lump:
.Find_Lump_Start:
  mov       r10d, [Lump_Count]                                  ; load the number of lumps
  imul      rax, r10, Lump_size                                 ; bytes of the table
  lea       r11, [Lumps]                                        ; load its address
  add       rax, r11                                            ; address behind the last one
.Find_Lump_Next:
  sub       rax, Lump_size                                      ; go one entry back
  cmp       rax, r11                                            ; compare with the first one
  jb        .Find_Lump_None                                     ; branch if we are before it
  cmp       [rax+Lump.name], rcx                                ; is it this name?
  jne       .Find_Lump_Next                                     ; repeat if not
  ret                                                           ; return to caller
.Find_Lump_None:
  xor       eax, eax                                            ; there is no such lump
  ret                                                           ; return to caller
```

And the program that shows a directory:

**`WEEK077/header.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Load_File                                                ; loads a whole file into memory
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Form_Head:
  db        "%.4s with %d lumps, directory at %d", 10, 0        ; first line
Form_Lump:
  db        "%-8.8s  place %5d  size %5d", 10, 0                ; one line for each lump

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows what is in a WAD file.
;
; @details It works with the bytes of the file, without any table.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Load_File                                           ; load all bytes
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  mov       rbx, rax                                            ; keep the address
  mov       r12d, [rbx+4]                                       ; load the number of lumps
  mov       r13d, [rbx+8]                                       ; load the place of the directory
  lea       rcx, [Form_Head]                                    ; load address of the line
  mov       rdx, rbx                                            ; the first four letters
  mov       r8d, r12d                                           ; load the number
  mov       r9d, r13d                                           ; load the place
  call      printf                                              ; show the header
  add       r13, rbx                                            ; address of the first entry
.main_Next:
  lea       rcx, [Form_Lump]                                    ; load address of the line
  lea       rdx, [r13+8]                                        ; load address of the name
  mov       r8d, [r13]                                          ; load the place of the lump
  mov       r9d, [r13+4]                                        ; load its size
  call      printf                                              ; show the lump
  add       r13, 16                                             ; go to the next entry
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Let `header.asm` read `freedoom2.wad`. How many lumps are there? Can you guess from the names what is in them?
> 2. Change the first letter of a copy of `book.wad` in a hex editor. What does `Add_Wad` say now?
> 3. In `all.asm`, load the map first and Freedoom last. Which `MAP01` wins?

---

## Part 6: Common mistakes

- **The directory is searched behind the header.** It is nearly always at the **end** of the file. Read place 8.
- **An entry is counted with 12 bytes.** It has 16: 4 + 4 + 8.
- **A name is printed with `%s`.** Names with eight letters have no zero.
- **Small letters.** `"map01"` and `"MAP01"` are different numbers.
- **The memory is given back too early.** All lumps lie in the block of the file. As long as you need them, it must stay.

See every line of the programs of this chapter at work in [WEEK077a.md](WEEK077a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Read the bytes

A WAD begins with these bytes: `49 57 41 44 03 00 00 00 4C 01 00 00`. Which kind is it? How many lumps does it have? Where is the directory? How long is the whole file, if the directory is its end?

### 2. An entry

Here is an entry of a directory. Write down the place, the size and the name.

`0C 00 00 00 D2 00 00 00 54 48 49 4E 47 53 00 00`

How many bytes does the name use, and what are the other ones?

### 3. Name and number

Which number is the name `AB`? Write it in hex. And which one is `BA`? Which of the two is larger?

### 4. Be the repair shop

`broken.asm` says “there is no such lump”. But you can see `VERTEXES` in the directory. Find the mistake. Repair it so that it doesn’t matter how somebody writes the name.

### 5. Find the liar

A WAD of 1,000 bytes says that it has 2 lumps and a directory at place 960. The first entry has the place 12 and the size 500, the second one the place 512 and the size 500. Which test in `Add_Wad` refuses this file? Calculate.

### 6. The largest lump

Write `largest.asm`. It loads all three WADs and finds the lump with the most bytes. Try it with `cmova`, without a jump.

### 7. How many sounds?

All sounds of Freedoom have names that begin with `DS`. Write `kinds.asm`. It counts them, and also all lumps without bytes. The first two letters are the lowest 16 bits of the name.

### 8. For the game

Write `make.asm`. It builds **its own WAD file**: a header, one lump with a text, and a directory. NASM can calculate all places: `dd Own_Directory-Own_Wad`. Then load the file with `Add_Wad` and print the text of the lump. If your engine can read it, so can Ultimate Doom Builder and SLADE.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. What are the three parts of a WAD?
2. What stands in the 12 bytes of the header?
3. Why does a map begin with an empty lump?
4. Why can a name be compared with one `cmp`?
5. Why does `Find_Lump` begin at the end?
6. What could happen if the engine trusted every size in a file?
7. *Chapter 40:* Which two functions tell you how long a file is?
8. *Chapter 36:* How do you get from one struct in an array to the next one?
9. *Chapter 4:* Which decimal number is `D2`?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK077`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK077
```

| Program | What it does |
| --- | --- |
| [all.asm](all.asm) | Loads three WAD files and finds two maps with the same name. |
| [broken.asm](broken.asm) | A program with a mistake: the lump is in the file, but it isn't found. |
| [fixed.asm](fixed.asm) | Solution: Pack_Name makes large letters. *(solution of an exercise)* |
| [header.asm](header.asm) | Reads the header and the directory of a WAD file. |
| [kinds.asm](kinds.asm) | Solution: counts the pictures and sounds of Freedoom. *(solution of an exercise)* |
| [largest.asm](largest.asm) | Solution: finds the largest lump of all. *(solution of an exercise)* |
| [make.asm](make.asm) | Solution: writes a WAD file of its own and reads it again. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 all
PS> .\all.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK077a.md](WEEK077a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [54-wad.pdf](../textbook/steps/54-wad.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A WAD has a header, lumps and a directory.
2. The header says where the directory is.
3. Eight letters fit into one register.
4. Then one comparison finds a name.
5. Check every number that comes from a file.

---

## Glossary

|                |                                                          |
| -------------- | -------------------------------------------------------- |
| **WAD**        | One file with all the data of a game or a map.           |
| **lump**       | One piece of data in a WAD, with a name.                 |
| **directory**  | The list that says where each lump is.                   |
| **header**     | The first bytes of a file. They say what the rest means. |
| **IWAD, PWAD** | A whole game, or something that is added to it.          |

---

## Additional Resources

- [Slides of this week](WEEK077-SLIDES.pdf)
- [Every step in GDB](WEEK077a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/54-wad.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 76](../WEEK076/WEEK076.md) | [All weeks](../README.md#syllabus) | [Week 78](../WEEK078/WEEK078.md)
