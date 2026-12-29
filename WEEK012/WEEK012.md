# Week 12: Speed: Caches, Pipelines and Why Memory Is Slow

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

- Explain why memory is slow and what a cache does
- Say what a cache line is
- Explain how a processor works on many instructions at once
- Measure the speed of memory yourself

This week belongs to **Chapter 10: Why memory is slow and processors are fast** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 11

Last week was about *The Processor: Jumping Another Way and the Sixteen Registers*. You should be able to explain these sentences in your own words:

- A jump is nothing but a new number in `rip`
- There are sixteen general registers with 64 bits
- `rsp` points to the top of the stack
- The flags remember facts about the last result

---

The last chapter told you the truth, but it was the truth of 1980. One instruction after the other: that is still what your program *sees*. Inside, a modern processor does something much wilder. You don’t need it to write correct programs. You need it to write a fast game.

---

## Part 1: The long way to memory

A processor with 4 GHz has a new beat every 0.25 nanoseconds. A nanosecond is a billionth of a second. Main memory needs about 80 to 100 nanoseconds to answer. So one single read can cost more than 300 beats.

These numbers are too small to feel. Let us make them larger. Imagine that one beat takes one second:

| **Where the number lies** | **Real time**        | **If a beat took one second** |
| ------------------------- | -------------------- | ----------------------------- |
| register                  | 0.25 ns              | 1 second                      |
| first cache               | about 1 ns           | 5 seconds                     |
| second cache              | about 4 ns           | a quarter of a minute         |
| third cache               | about 15 ns          | 1 minute                      |
| main memory               | about 90 ns          | 6 minutes                     |
| SSD                       | about 50,000 ns      | more than 2 days              |
| server in another country | about 100,000,000 ns | more than 12 years            |

The exact numbers are different in each computer. But the steps between them are always about this large.

---

## Part 2: The cache

A cook who needs salt does not walk to the storage room for each pinch. The salt stays on the table. A processor does the same. It has small, very fast memories of its own, built from the loops of chapter 7. They are called cache.

When your program reads an address, the processor first looks into the cache:

- The number is there: a cache hit. It is ready after a few beats.
- It is not there: a cache miss. The processor gets it from the next memory and also keeps a copy in the cache. The next time it will be a hit.

There are three levels. Each is larger and slower than the one before:

![Figure](img/WEEK012-FIG01.svg)

*The memories of a computer. The sizes are those of one real processor.*

Level 1 is even divided into two halves, one for instructions and one for data.

Your program sees none of this. There is no instruction “read from the cache”. You read an address, and you always get the right number. Only the time is different.

---

## Part 3: Cache lines

The cache never gets a single byte. It always gets 64 bytes at once, a cache line. If you read address `0x1008`, the whole line from `0x1000` to `0x103F` comes along.

Why? Because programs usually need the neighbors next. If you add up a list of dwords, only the first read is slow. Sixteen numbers lie in one line, so the next fifteen are already there.

> **Stop and predict**
>
> A picture has 1,920 × 1,080 points with four bytes each. The points of one row lie next to each other in memory. Two programs paint all points black. One goes row by row, the other column by column. Both do the same number of writes. Which one is faster, and why?
>
> My answer: \_\_\_\_\_\_\_\_

Row by row is faster, often several times. Sixteen neighbors share a line, so only every sixteenth write has to wait. The other program jumps 7,680 bytes with each step and needs another line each time. When it comes back for the second column, many of the lines have already left the cache.

Remember this rule, because it is the most important one about speed: **put things that are used together next to each other.**

> **Look deeper**
>
> How does the cache find an address so fast? It divides the address. The lowest six bits say which byte of the line you want, because 2<sup>6</sup> = 64. The next bits say in which small group the line must lie. Each group has only a few places, perhaps twelve. All of them compare their stored address with yours at the same time. If the group is full, the line that was not used for the longest time has to go, or one that is close to it.

---

## Part 4: The code of this lesson

You don’t have to believe me. Measure it. The instruction `rdtsc` reads a counter that runs in the processor all the time. The program reads the counter, makes four million reads, reads it again, and divides the difference by the number of reads. It does that twice: once in a small room of 16 KiB, which fits into the first cache, and once with wide jumps through 256 MiB.

**`WEEK012/speed.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gets memory from the heap
extern memset                                                   ; fills memory with one byte
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

ROOM                          equ 0x10000000                    ; 256 million bytes
NEAR_MASK                     equ 0x3FFF                        ; stay inside 16,384 bytes
FAR_MASK                      equ ROOM-1                        ; use all of it
NEAR_STEP                     equ 64                            ; way to the next place
FAR_STEP                      equ 262336                        ; way to a place that is far away
READS                         equ 4000000                       ; number of reads

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%s memory: %d ticks for each read", 10, 0          ; line for one result
Word_Near:
  db        "near", 0                                           ; name of the first test
Word_Far:
  db        "far ", 0                                           ; name of the second test

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Measures the time of many reads.
;
; @details Each address needs the number of the last read, so the processor has to wait for it.
;
; @param   rbx  address of the memory
; @param   r12d  way to the next place
; @param   r13d  mask that keeps the place inside
; @retval  eax  ticks for each read
;
Measure:
.Measure_Start:
  rdtsc                                                         ; read the clock into edx and eax
  shl       rdx, 32                                             ; move the upper half to its place
  or        rax, rdx                                            ; put both halves together
  mov       r8, rax                                             ; keep the start
  xor       r9d, r9d                                            ; begin at place 0
  mov       ecx, READS                                          ; load the number of reads
.Measure_Next:
  mov       eax, [rbx+r9]                                       ; read four bytes, they are 0
  add       r9d, eax                                            ; use the number
  add       r9d, r12d                                           ; go to the next place
  and       r9d, r13d                                           ; stay inside
  dec       ecx                                                 ; count down
  jnz       .Measure_Next                                       ; repeat for all reads
.Measure_Stop:
  rdtsc                                                         ; read the clock again
  shl       rdx, 32                                             ; move the upper half to its place
  or        rax, rdx                                            ; put both halves together
  sub       rax, r8                                             ; calculate the time
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, READS                                          ; load the number of reads
  div       rcx                                                 ; calculate the time of one read
  ret                                                           ; return to caller

;
; @brief   Tests near and far memory.
;
; @details The memory is written once, so that Windows really gives it to us.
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
  mov       ecx, ROOM                                           ; load the number of bytes
  call      malloc                                              ; get them
  mov       rbx, rax                                            ; keep the address
  mov       rcx, rax                                            ; load the address
  xor       edx, edx                                            ; load 0
  mov       r8d, ROOM                                           ; load the number of bytes
  call      memset                                              ; write 0 everywhere
.main_Near:
  mov       r12d, NEAR_STEP                                     ; load the short way
  mov       r13d, NEAR_MASK                                     ; load the small room
  call      Measure                                             ; measure it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Word_Near]                                    ; load address of the name
  mov       r8d, eax                                            ; load the ticks
  call      printf                                              ; show them
.main_Far:
  mov       r12d, FAR_STEP                                      ; load the long way
  mov       r13d, FAR_MASK                                      ; load the large room
  call      Measure                                             ; measure it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Word_Far]                                     ; load address of the name
  mov       r8d, eax                                            ; load the ticks
  call      printf                                              ; show them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `rdtsc`: reads the clock of the processor (chapter 48)
> - `shl`: moves all bits to the left (chapter 21)
> - `or`: turns bits on (chapter 21)
> - `mov`: copies a number (chapter 12)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `add`: adds (chapter 15)
> - `and`: keeps some bits and clears the others (chapter 21)
> - `dec`: subtracts 1 (chapter 15)
> - `jnz`: jumps if they were different (chapter 22)
> - `sub`: subtracts (chapter 15)
> - `div`: divides (chapter 20)
> - `ret`: goes back from a function (chapter 12)
> - `push`: puts a number on the stack (chapter 24)
> - `call`: goes to a function (chapter 25)
> - `lea`: calculates an address (chapter 19)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 speed.asm
PS> gcc speed.obj -o speed.exe
PS> .\speed.exe
near memory: 7 ticks for each read
far  memory: 569 ticks for each read
```

The same instructions, the same number of reads, and one test is eighty times slower. Your numbers will be different, and they change a little with every run. The ticks of this counter have a fixed speed. They are not exactly the beats of the clock, but they are close enough for us.

Look at `.Measure_Next`. The number that was read is added to the next place. All numbers are 0, so nothing changes. But the processor doesn’t know that. It must wait for each number before it knows the next address. Without this trick it would begin many reads at the same time, and we would not measure the waiting. Why can it do that? Read on.

---

## Part 5: The assembly line

Think of washing clothes: washing, drying, folding. Nobody waits with the second load until the first one is folded. As soon as the washer is empty, the next load goes in.

A processor does the same with instructions. While one is executed, the next one is decoded, and the one after it is fetched. This is called a pipeline:

![Figure](img/WEEK012-FIG02.svg)

*Four instructions in six beats, and not in twelve.*

Each instruction still takes three beats. But from the third beat on, one is finished in every beat. Real processors have around fifteen to twenty steps, and they have several lines side by side. So they can finish four or more instructions in one single beat.

---

## Part 6: Out of order

Some instructions must wait for others:

```nasm
  mov       eax, [rbx]
  add       eax, 1
  mov       ecx, 7
```

Line 2 needs the number from line 1. If line 1 has to go to main memory, line 2 must wait. This is called a dependency. But line 3 has nothing to do with them. So a modern processor does line 3 first. It looks at hundreds of instructions at once and begins each one as soon as its numbers are there.

At the end it puts the results back into the order of your program. So for your program it looks as if everything had happened line by line. This promise is kept very strictly. Only the clock can tell that something else is going on.

---

## Part 7: Guessing

A pipeline has an enemy: the jump that depends on a flag. While `je` is still being decoded, the processor already has to fetch the next instruction. But which one? It does not know yet if the jump will happen.

So it guesses. A circuit called branch prediction remembers how each jump went in the past. A loop that runs a hundred times jumps back 99 times. After a few rounds the guess is “back again”, and it is right almost every time.

If the guess was wrong, everything that was begun must be thrown away. That costs about fifteen to twenty beats. So a jump that is always the same is almost free, and one that behaves like a coin is expensive. In the game we will sometimes calculate something without a jump, just because of this.

---

## Part 8: More than one processor

For a long time clocks got faster every year. Around 2005 that ended. The chips would have become too hot. So the makers put several complete processors on one chip. Each is called a core, and each has its own registers, its own `rip` and its own first cache.

Eight cores can follow eight programs at the same time. But they don’t make *one* program faster by themselves. The program has to divide its work, and that is not easy. Ten bakers can’t bake one cake ten times faster. You will learn to divide work in chapter 45.

---

## Part 9: What this means for your game

A game shows perhaps 60 pictures in a second. So it has 16.7 thousandths of a second for each one. That is about 67 million beats. It sounds like a lot, but if each beat waited for main memory, there would only be time for 185,000 reads. A picture has two million points.

So write a correct program first. Then measure. Then change the part that really takes the time. Guessing what is slow goes wrong even for people who have done it for decades.

> **Try it**
>
> Change `NEAR_MASK` from `0x3FFF` to `0xFFFFF`, which is 1 MiB. Then try `0xFFFFFF`, which is 16 MiB. Write down the ticks. Can you see where one cache ends and the next one begins?

---

## Part 10: Common mistakes

- **“More GHz always means faster.”** It depends on how many instructions are finished in a beat, and on how often the processor waits for memory.
- **“The cache changes what my program does.”** It only changes how long it takes.
- **“I should make every line fast.”** Most of the time is spent in very few lines. Find them first.

See every line of the programs of this chapter at work in [WEEK012a.md](WEEK012a.md).

---

## Part 11: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Sort by speed

Write the numbers 1 to 6 in front of the lines, the fastest one first.

\_\_\_\_\_\_\_\_ main memory

\_\_\_\_\_\_\_\_ register

\_\_\_\_\_\_\_\_ SSD

\_\_\_\_\_\_\_\_ first cache

\_\_\_\_\_\_\_\_ a server in another country

\_\_\_\_\_\_\_\_ third cache

### 2. Who lives in the same line?

A cache line has 64 bytes, and its address always ends with `00`, `40`, `80` or `C0` in hex. Your program reads `0x1048`. Which of these addresses are in the cache now?

| **Address** | **In the cache?** |
| ----------- | ----------------- |
| `0x1040`    |                   |
| `0x103F`    |                   |
| `0x107F`    |                   |
| `0x1080`    |                   |

### 3. Count the misses

A list has 256 bytes and begins at the start of a cache line. The cache is empty. You read all 64 dwords, one after the other. How many of the reads are misses? How many would it be, if each of the 64 dwords lay in a line of its own?

### 4. Fill the assembly line

An instruction needs three steps, and each step takes one beat. How many beats do 10 instructions need without a pipeline, and how many with one? Draw it, if you are not sure.

### 5. What must wait?

Which of these instructions must wait for another one, and for which?

```nasm
  mov       eax, [rbx]
  mov       ecx, [rdx]
  add       eax, 1
  add       eax, ecx
```

### 6. For the game

A game has 1,000 enemies. Everything about one enemy needs 64 bytes: place, health, picture and so on. Now you want to know how many are still alive, and for that you only need the health, a dword. Way A: the enemies lie one after the other, each with all of its 64 bytes. Way B: the healths of all enemies lie in a list of their own. How many cache lines must be read each time?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 12: Review

1. What is a cache miss?
2. How many bytes does a cache line have?
3. Why is it good to store the points of a row next to each other?
4. What is the difference between a pipeline and several cores?
5. Why does a processor guess at a jump?
6. *Chapter 9:* What does `rip` hold?
7. *Chapter 8:* How many transistors does one bit need in SRAM, and how many in DRAM?
8. *Chapter 4:* How many bytes lie from `0x1000` to `0x103F`, both included?

---

## Part 13: The Programs of This Week

All programs of this chapter lie in the folder `WEEK012`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK012
```

| Program | What it does |
| --- | --- |
| [speed.asm](speed.asm) | Measures how long the processor waits for near and far memory. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 speed.asm
PS> gcc speed.obj -o speed.exe
PS> .\speed.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK012a.md](WEEK012a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [10-speed.pdf](../textbook/steps/10-speed.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Waiting for memory costs far more than calculating.
2. A cache keeps copies of the bytes that were used last.
3. Memory moves in cache lines of 64 bytes.
4. Data that lies next to each other is fast.
5. Processors guess where a jump goes, and a wrong guess costs time.

---

## Glossary

|                           |                                                              |
| ------------------------- | ------------------------------------------------------------ |
| **cache**                 | Small, fast memory in the processor that keeps copies of main memory. |
| **cache hit, cache miss** | The number was in the cache, or it was not.                  |
| **cache line**            | 64 bytes that travel together.                               |
| **pipeline**              | Several instructions are in work at once, each in another step. |
| **dependency**            | An instruction needs the result of another one.              |
| **branch prediction**     | A circuit that guesses which way a jump will go.             |
| **core**                  | A complete processor. A chip has several of them.            |

---

## Additional Resources

- [Slides of this week](WEEK012-SLIDES.pdf)
- [Every step in GDB](WEEK012a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/10-speed.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 11](../WEEK011/WEEK011.md) | [All weeks](../README.md#syllabus) | [Week 13](../WEEK013/WEEK013.md)
