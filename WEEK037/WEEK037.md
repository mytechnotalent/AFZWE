# Week 37: Frames: The Chain, Pointers to Local Variables and Buffer Overflow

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

- Give a function room for its own numbers
- Use `rbp` as a fixed point
- Explain how one function can change the numbers of another one
- See how a list can destroy what lies next to it

This week belongs to **Chapter 26: Frames: where a function keeps its things** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 36

Last week was about *Frames: Local Variables and rbp as a Fixed Point*. You should be able to explain these sentences in your own words:

- A frame is the room of one `call` on the stack
- `push` `rbp` and `mov` `rbp`, `rsp` build it
- Local variables stand below `rbp`
- `leave` takes the frame down

---

## Part 1: The chain

`rbp` is saved in the first line of the prologue. So at the address in `rbp` lies the `rbp` of the caller. And at **that** address lies the `rbp` of its caller. All frames hang together like a chain:

**`WEEK037/chain.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "frame %d begins %lld bytes below "                 ; first part of the line
  db        "the first one", 10, 0                              ; second part of the line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Goes from its own frame back to the first one.
;
; @details At rbp lies the rbp of the caller. That makes a chain.
;
; @param   r12  rbp of the first frame
; @retval  None
;
Show_Chain:
.Show_Chain_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  push      rbx                                                 ; push rbx to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rbp                                            ; begin with this frame
  mov       r13d, 3                                             ; it is number 3
.Show_Chain_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       r8, r12                                             ; load the first frame
  sub       r8, rbx                                             ; how far below is this one?
  mov       edx, r13d                                           ; load its number
  call      printf                                              ; show both
  mov       rbx, [rbx]                                          ; go to the frame of the caller
  dec       r13d                                                ; it has a smaller number
  jnz       .Show_Chain_Next                                    ; repeat for all three
.Show_Chain_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Only makes a frame with 32 bytes and calls on.
;
; @details The frame of Show_Chain will lie below it.
;
; @param   r12  rbp of the first frame
; @retval  None
;
Middle:
.Middle_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 32                                             ; make room
.Middle_Call:
  call      Show_Chain                                          ; show all frames
.Middle_Pop_Registers:
  leave                                                         ; release the room and pop rbp
  ret                                                           ; return to caller

;
; @brief   Makes the first frame.
;
; @details r12 keeps its rbp.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; make room, 48 bytes with r12
  mov       r12, rbp                                            ; keep the first frame
.main_Call:
  call      Middle                                              ; go one step deeper
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 chain.asm
PS> gcc chain.obj -o chain.exe
PS> .\chain.exe
frame 3 begins 112 bytes below the first one
frame 2 begins 64 bytes below the first one
frame 1 begins 0 bytes below the first one
```

`main` calls `Middle`, and `Middle` calls `Show_Chain`. Then `Show_Chain` goes back through the chain with a single instruction in a loop:

```nasm
  mov       rbx, [rbx]                                          ; go to the frame of the caller
```

The first frame has 48 bytes of its own room, plus 8 for the return address and 8 for the saved `rbp`. Together that is 64, the distance in the output. This is how a debugger can find out which functions are waiting.

> **Look deeper**
>
> Is `rbp` really necessary? No. A function that always knows how far `rsp` has moved can use `rsp` alone, and then `rbp` is free for something else. Compilers do that when they should make fast code. The large programs in this book do it too: they save registers, take a fixed amount of room and never move `rsp` again. Use `rbp` if the function has several local numbers, or if `rsp` moves in the middle.

---

## Part 2: Changing the numbers of another function

A function gets copies. If you hand it the number 70, it can do what it wants with its copy. Yours stays 70.

But sometimes it **should** change yours. Then you don’t hand over the number. You hand over its **address**:

```nasm
  lea       rcx, [rbp-4]                                        ; load the first address
  lea       rdx, [rbp-8]                                        ; load the second address
  call      Swap                                                ; swap them
```

It is like the difference between a photo of your room and the key to it. With the photo somebody knows what the room looks like. With the key they can move the furniture. You will see this in the next chapters all the time: `scanf` wants the address of the place where it should put the number.

> **Watch out**
>
> Never give back the address of something in your own frame. When the function returns, its frame is gone. The address still exists, but the next `call` writes over it. This is a *dangling pointer*, and it is hard to find, because it often works for a while.

---

## Part 3: When a list is too long

Now something important. In this program a list has room for four numbers. Directly behind it in memory lies another number: a door that is closed, 0. The program writes **five** numbers into the list.

![Figure](img/WEEK037-FIG01.svg)

*The list grows over its neighbor.*

**`WEEK037/trample.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; numbers to write, room is for 4

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "door before %d, door after %d", 10, 0              ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes five numbers into a list with room for four.
;
; @details The list lies at rbp-32, and the door behind it at rbp-16.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 64                                             ; room for the frame and printf
.main_Prepare:
  mov       dword [rbp-16], 0                                   ; the door is closed
  mov       eax, [rbp-16]                                       ; load the door
  mov       [rbp-12], eax                                       ; remember how it was
  mov       ecx, 0                                              ; begin with the first place
.main_Next:
  mov       dword [rbp-32+rcx*4], 1                             ; write one number
  inc       ecx                                                 ; go to the next place
  cmp       ecx, COUNT                                          ; compare with the count
  jl        .main_Next                                          ; repeat for all numbers
.main_Show:
  mov       edx, [rbp-12]                                       ; load the door from before
  mov       r8d, [rbp-16]                                       ; load the door from now
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 trample.asm
PS> gcc trample.obj -o trample.exe
PS> .\trample.exe
door before 0, door after 1
```

**`WEEK037/trample.asm`**

```nasm
.main_Next:
  mov       dword [rbp-32+rcx*4], 1                             ; write one number
  inc       ecx                                                 ; go to the next place
  cmp       ecx, COUNT                                          ; compare with the count
  jl        .main_Next                                          ; repeat for all numbers
```

The door is open now. No instruction ever said “open the door”. NASM saw nothing wrong, and neither did the processor: all of these bytes belong to the program, so writing there is allowed.

This is a buffer overflow. It is the most famous security hole in the history of computers. Look at the first picture of this chapter again. Above the locals lies the **return address**. If a list in a frame gets its numbers from outside, from a file or from the internet, and nobody checks the length, then a stranger can write over the return address. And then the stranger decides where `ret` goes.

Three things protect programs today. Pages of the stack may not contain code. Addresses change with every start. And compilers put a secret number in front of the return address and check it before `ret`. But the first protection is you: **know how much room there is, and check before you write.**

---

## Part 4: The code of this lesson

**`WEEK037/average.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "average %d, rest %d", 10, 0                        ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates and shows the average of three numbers.
;
; @details sum lies at rbp-4 and rest at rbp-8.
;
; @param   ecx  the first number
; @param   edx  the second number
; @param   r8d  the third number
; @retval  None
;
Show_Average:
.Show_Average_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 48                                             ; room for the numbers and printf
.Show_Average_Add:
  mov       [rbp-4], ecx                                        ; sum is the first number
  add       [rbp-4], edx                                        ; add the second number
  add       [rbp-4], r8d                                        ; add the third number
.Show_Average_Divide:
  mov       eax, [rbp-4]                                        ; load the sum
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 3                                              ; three numbers
  div       ecx                                                 ; eax is the average
  mov       [rbp-8], edx                                        ; keep the rest
.Show_Average_Show:
  mov       edx, eax                                            ; load the average
  mov       r8d, [rbp-8]                                        ; load the rest
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.Show_Average_Pop_Registers:
  mov       rsp, rbp                                            ; release the room
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

;
; @brief   Shows two averages.
;
; @details Each call gets a fresh frame.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the first number
  mov       edx, 20                                             ; load the second number
  mov       r8d, 60                                             ; load the third number
  call      Show_Average                                        ; calculate and show
  mov       ecx, 1                                              ; load the first number
  mov       edx, 2                                              ; load the second number
  mov       r8d, 5                                              ; load the third number
  call      Show_Average                                        ; calculate and show
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Let the function calculate the average of three numbers with a rest of 1. Which numbers do you take?
> 2. Change `COUNT` in `trample.asm` to 4. What does the line show now? What happens with 8? Think about which places are written before you run it.
> 3. Stop at `Show_Average` with `gdb`, do four `stepi` and look at `x/4xw $rbp-16`.

---

## Part 5: Common mistakes

- **`pop rbp` without releasing the room first.** `rbp` gets a local number, and `ret` gets another one.
- **Room that is too small.** Two dwords need 8 bytes, but keep `rsp` at 16 bytes and take 16.
- **Reading a local before writing it.**
- **`[rbp+4]` and not `[rbp-4]`.** Above `rbp` lie the saved `rbp` and the return address.

See every line of the programs of this chapter at work in [WEEK037a.md](WEEK037a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Read the frame

`rbp` is `0x2FF0`. Fill in the addresses.

| **What**                  | **Address** |
| ------------------------- | ----------- |
| `[rbp-4]`                 |             |
| `[rbp-16]`                |             |
| the saved `rbp`           |             |
| the return address        |             |
| `rsp` after `sub rsp, 32` |             |

### 2. Put the lines in order

```nasm
[  ]  mov       dword [rbp-4], 8
[  ]  pop       rbp
[  ]  mov       rbp, rsp
[  ]  mov       eax, [rbp-4]
[  ]  push      rbp
[  ]  mov       rsp, rbp
[  ]  sub       rsp, 16
```

### 3. Fill the gaps

6 × 7 + 6

```nasm
push      rbp                       ; push rbp to the stack
mov       _____, rsp                ; the frame begins here
sub       rsp, 16                   ; make room
mov       dword [rbp-4], 6          ; store the first number
mov       dword [rbp-8], 7          ; store the second number
mov       eax, _____                ; load the first number
imul      eax, [rbp-8]              ; multiply by the second one
add       eax, _____                ; add the first one
_____                               ; release the room and pop rbp
ret                                 ; return to Windows
```

### 4. Trace it

At the start `rsp` is `0x2008` and `rbp` is `0x9000`. Write the addresses in hex.

|     | **After this line**    | **`eax`** | **`rbp`** | **`rsp`** |
| --- | ---------------------- | --------- | --------- | --------- |
| 1   | `push rbp`             |           |           |           |
| 2   | `mov rbp, rsp`         |           |           |           |
| 3   | `sub rsp, 16`          |           |           |           |
| 4   | `mov dword [rbp-4], 9` |           |           |           |
| 5   | `mov eax, [rbp-4]`     |           |           |           |
| 6   | `mov rsp, rbp`         |           |           |           |
| 7   | `pop rbp`              |           |           |           |

### 5. Be the repair shop

The program should give 5. It crashes. Draw the frame, and find out which number `ret` takes as its address.

**`WEEK037/broken.asm`**

```nasm
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; the frame begins here
  sub       rsp, 16                                             ; make room
  mov       qword [rbp-8], 5                                    ; store a number
  mov       qword [rbp-16], 0                                   ; store another number
  mov       eax, [rbp-8]                                        ; load the first number
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to Windows
```

### 6. How much is destroyed?

A list of 8 dwords begins at `rbp-32`. A loop writes numbers into it, but it doesn’t stop in time. Which place does number 9 destroy, counted from 1? And number 11? What happens at `ret`?

### 7. Swap

Write a function `Swap` that gets two addresses and swaps the dwords that lie there. `main` has two local numbers, 70 and 3, and gives the first one back after the swap. Hint: you need two registers in `Swap`, because the processor can’t move from memory to memory.

### 8. For the game

The player stands in column 3 and row 9 of a map. The treasure lies in column 10 and row 4. The player can only move to the side and up or down. How many steps is that? Take your function `Distance` from the last chapter and call it two times. The first result must survive the second call, so keep it in a local variable. Write `route.asm`. Enemies in many games use this number to decide if you are near.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. What is a frame?
2. Which three lines make a frame?
3. Why do we use `rbp` and not only `rsp`?
4. What lies at `[rbp]`, and what at `[rbp+8]`?
5. How can a function change a number of its caller?
6. What is a buffer overflow?
7. *Chapter 25:* Which address does `call` push?
8. *Chapter 24:* What does `push rbp` do with `rsp`?
9. *Chapter 19:* What is the difference between `mov` and `lea` with `[rbp-4]`?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK037`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK037
```

| Program | What it does |
| --- | --- |
| [average.asm](average.asm) | A function with room of its own. |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [chain.asm](chain.asm) | Follows the frames from function to function. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [route.asm](route.asm) | Solution: how many steps to the treasure? *(solution of an exercise)* |
| [swap.asm](swap.asm) | Solution: swaps two numbers of another function. *(solution of an exercise)* |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |
| [trample.asm](trample.asm) | A list that grows over its neighbor. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 average.asm
PS> gcc average.obj -o average.exe
PS> .\average.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK037a.md](WEEK037a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [26-frames.pdf](../textbook/steps/26-frames.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Each saved `rbp` points to the frame of the caller.
2. An address lets a function change the numbers of another one.
3. A list that is too long can overwrite the return address.
4. Always check the length before you write.

---

## Glossary

|                        |                                                              |
| ---------------------- | ------------------------------------------------------------ |
| **frame**              | The part of the stack that belongs to one call.              |
| **local variable**     | A number in a frame. It exists only while the function runs. |
| **base pointer**       | The register `rbp`, the fixed point of a frame.              |
| **prologue, epilogue** | The lines that make a frame and remove it.                   |
| **compiler**           | A program that turns a language like C into machine code.    |
| **buffer overflow**    | Writing behind the end of a list, over other data.           |

---

## Additional Resources

- [Slides of this week](WEEK037-SLIDES.pdf)
- [Every step in GDB](WEEK037a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/26-frames.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 36](../WEEK036/WEEK036.md) | [All weeks](../README.md#syllabus) | [Week 38](../WEEK038/WEEK038.md)
