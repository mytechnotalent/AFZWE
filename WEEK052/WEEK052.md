# Week 52: Build Your Own Heap: A Tiny Allocator and a Label on Every Room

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

- Write a tiny heap in a dozen instructions
- Explain what lies in front of every room
- Cut free pieces and glue them together again
- Say why games like to throw everything away at once

This week belongs to **Chapter 39: Build your own heap** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 51

Last week was about *The Heap: malloc, free and Four Classic Mistakes*. You should be able to explain these sentences in your own words:

- `malloc` gives an address, or 0 if there is no room
- Whoever owns a room gives it back once
- Never use a room after `free`
- Growing lists double their size
- Write down who owns what

---

`malloc` looks like magic. You ask for 40 bytes, and there they are. But somebody has to know which bytes are free. In this chapter you are this somebody. A part of a program that gives out memory is called an allocator, and you will write two of them.

---

## Part 1: The simplest heap of the world

Take a big block, and remember how much of it is used. Whoever asks gets the next free bytes. That is all:

**`WEEK052/line.asm`**

```nasm
Give:
.Give_Round:
  lea       eax, [rcx+15]                                       ; expect a rest
  and       eax, ~15                                            ; round up to a multiple of 16
  mov       r10d, [Used]                                        ; load how much is used
  add       eax, r10d                                           ; add the new room
  cmp       eax, SIZE                                           ; does it fit?
  ja        .Give_Full                                          ; no, the block is full
  mov       [Used], eax                                         ; keep the new end
  lea       rax, [Block]                                        ; load address of the block
  add       rax, r10                                            ; the room begins at the old end
  ret                                                           ; return to caller
```

**`WEEK052/line.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Used:
  dd        0                                                   ; bytes that are used already
Text:
  db        "%3d bytes: place %d", 10, 0                        ; line for one room

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a room from the big block.
;
; @details It only moves one address on. Every room begins at a multiple of 16.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room, or 0 if the block is full
;
Give:
.Give_Round:
  lea       eax, [rcx+15]                                       ; expect a rest
  and       eax, ~15                                            ; round up to a multiple of 16
  mov       r10d, [Used]                                        ; load how much is used
  add       eax, r10d                                           ; add the new room
  cmp       eax, SIZE                                           ; does it fit?
  ja        .Give_Full                                          ; no, the block is full
  mov       [Used], eax                                         ; keep the new end
  lea       rax, [Block]                                        ; load address of the block
  add       rax, r10                                            ; the room begins at the old end
  ret                                                           ; return to caller
.Give_Full:
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller

;
; @brief   Asks for a room and shows where it lies.
;
; @details -1 means that there was none.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room
;
Show_Room:
.Show_Room_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep the address
  mov       r8d, -1                                             ; expect that there is none
  cmp       r12, 0                                              ; is there one?
  je        .Show_Room_Show                                     ; no, show it
  lea       r10, [Block]                                        ; load address of the block
  sub       rax, r10                                            ; how far is it from the start?
  mov       r8d, eax                                            ; load the place
.Show_Room_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the size
  call      printf                                              ; show it
  mov       rax, r12                                            ; load the address
.Show_Room_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for four rooms.
;
; @details The last wish is too large for the rest.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the size
  call      Show_Room                                           ; ask for a room
  mov       ecx, 40                                             ; load the size
  call      Show_Room                                           ; ask for a room
  mov       ecx, 100                                            ; load the size
  call      Show_Room                                           ; ask for a room
  mov       ecx, 200                                            ; load the size
  call      Show_Room                                           ; ask for a room
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 line.asm
PS> gcc line.obj -o line.exe
PS> .\line.exe
 10 bytes: place 0
 40 bytes: place 16
100 bytes: place 64
200 bytes: place -1
```

The first two instructions round the wish up to a multiple of 16. `lea eax, [` … `+15]` adds the largest possible rest, and `and eax, ~15` clears the lowest four bits. You know both from chapter 20 and chapter 21. 10 becomes 16, and 40 becomes 48.

This allocator is extremely fast. It has only one weakness: it can’t take a single room back. It could only forget **everything** at once, by setting `Used` to 0. Keep that in mind. It will be the solution to one of the exercises.

---

## Part 2: A label on every room

To take back a room, the allocator must know how large it is. But `free` only gets an address! So where is the size?

Directly **in front of** the room. The allocator takes 16 bytes more than you asked for, and writes its notes there. This part is called a header:

**`WEEK052/pieces.asm`**

```nasm
struc Piece                                                     ; header in front of every room
.size:
  resq      1                                                   ; bytes, together with the header
.free:
  resq      1                                                   ; 1 if nobody uses it
endstruc
```

![Figure](img/WEEK052-FIG01.svg)

*Every piece begins with a header of 16 bytes.*

The headers form a chain through the block. From the first one you add its size, and you are at the next one. So the whole block can be read like a book:

**`WEEK052/pieces.asm`**

```nasm
.Show_Pieces_Next:
  mov       rdx, [rbx+Piece.size]                               ; load the size
  mov       eax, '-'                                            ; expect a free piece
  mov       r10d, '#'                                           ; and this for a used one
  cmp       qword [rbx+Piece.free], 0                           ; is it used?
  cmove     eax, r10d                                           ; yes, take the other letter
  lea       rcx, [Form]                                         ; load address of the line
  mov       r8d, eax                                            ; load the letter
  call      printf                                              ; show it
  add       rbx, [rbx+Piece.size]                               ; go to the next piece
  lea       rax, [Block+SIZE]                                   ; load address behind the block
  cmp       rbx, rax                                            ; compare both
  jb        .Show_Pieces_Next                                   ; repeat for all
```

---

## Part 3: Giving

Someone wants 40 bytes. With the header that is 56, rounded up 64. The function walks from header to header until it finds a free piece that is large enough. This is called first fit. If the piece is much too large, it is cut in two: the front part becomes the room, and the rest gets a header of its own.

**`WEEK052/pieces.asm`**

```nasm
.Give_Look:
  cmp       qword [rax+Piece.free], 0                           ; does somebody use it?
  je        .Give_Next                                          ; yes, go on
  cmp       [rax+Piece.size], r10                               ; is it large enough?
  jae       .Give_Found                                         ; yes, take it
.Give_Next:
  add       rax, [rax+Piece.size]                               ; go to the next piece
  cmp       rax, r11                                            ; is this the end?
  jb        .Give_Look                                          ; no, look at it
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller
```

```nasm
.Give_Found:
  mov       r11, [rax+Piece.size]                               ; load its size
  sub       r11, r10                                            ; how much is left over?
  cmp       r11, SMALLEST                                       ; is it worth a cut?
  jb        .Give_Take                                          ; no, take all of it
  mov       [rax+Piece.size], r10                               ; the first part is the room
  mov       [rax+r10+Piece.size], r11                           ; the second part is a new piece
  mov       qword [rax+r10+Piece.free], 1                       ; nobody uses it
.Give_Take:
  mov       qword [rax+Piece.free], 0                           ; the piece is used now
  add       rax, Piece_size                                     ; the room begins behind the header
  ret                                                           ; return to caller
```

Read the last line but one. The function returns the address **behind** the header. The caller never learns that there are notes in front of the room.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK052`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK052
```

| Program | What it does |
| --- | --- |
| [arena.asm](arena.asm) | Solution: a heap for one level of a game. *(solution of an exercise)* |
| [bestfit.asm](bestfit.asm) | An allocator that takes the smallest piece that is large enough. *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [holes.asm](holes.asm) | Enough free memory, but no room. |
| [line.asm](line.asm) | A tiny heap that only moves on. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [pieces.asm](pieces.asm) | A heap that can use its rooms again. |
| [total.asm](total.asm) | Solution: how much memory is free? *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 arena.asm
PS> gcc arena.obj -o arena.exe
PS> .\arena.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK052a.md](WEEK052a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. The simplest heap only moves one number forward.
2. A header in front of a room holds its size.
3. Round sizes up so that addresses stay even.
4. A large `free` piece can be cut in two.

---

## Additional Resources

- [Slides of this week](WEEK052-SLIDES.pdf)
- [Every step in GDB](WEEK052a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/39-allocator.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 51](../WEEK051/WEEK051.md) | [All weeks](../README.md#syllabus) | [Week 53](../WEEK053/WEEK053.md)
