# Week 9: Memory: Addresses, Bytes and Little-Endian Order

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

- Explain how main memory keeps a bit
- Explain how an address finds its byte
- Say in which order the bytes of a number lie in memory
- Say why memory does not know what its bytes mean

This week belongs to **Chapter 8: Memory, byte by byte** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 8

Last week was about *Registers and the Clock: How a Loop of Gates Remembers a Bit*. You should be able to explain these sentences in your own words:

- Two gates in a loop can hold one bit
- A write wire decides when the bit may change
- The clock tells all parts when to take the next value
- A register is a row of such bits with one clock
- When the power is gone, the bits are gone

---

The registers of a processor hold only a few numbers. A game needs millions: every picture, every sound, every wall. They lie in the main memory, also called RAM. A computer with 16 GB of memory holds about 137 billion bits there. A flip-flop for each of them would be far too large and too expensive. So memory works in another way.

---

## Part 1: One bit, one bucket

A bit of main memory has only two parts: one transistor and one capacitor. A capacitor is two pieces of conductor with an insulator between them. You can put electrons on it, and they stay there, because there is no way out. Think of a tiny bucket for charge.

![Figure](img/WEEK009-FIG01.svg)

*One cell of main memory.*

- **Writing:** turn on the row wire. The transistor connects the bucket to the column wire. If the column wire is high, the bucket fills up: a 1. If it is low, the bucket empties: a 0. Turn off the row wire, and the charge is caught.
- **Reading:** turn on the row wire, and the charge of the bucket flows to the column wire. A very sensitive amplifier notices if the voltage went up or down a little.

You know this idea from the question in chapter 2: charge that can’t leave, stays.

But there are two problems.

**Reading destroys the bit.** The bucket is empty afterwards. So the memory must write every bit back at once, after each reading.

**The buckets leak.** The insulator is so thin that electrons escape. After a fraction of a second the bit would be lost. So the memory reads and writes back all rows again and again, many times in every second, even when nobody needs them. This is called refresh. The D in the name DRAM stands for *dynamic*: this memory must keep moving to stay the same.

|                       | **Register, cache (SRAM)** | **Main memory (DRAM)**        |
| --------------------- | -------------------------- | ----------------------------- |
| **one bit is**        | a loop of gates            | charge in a capacitor         |
| **parts for one bit** | six transistors or more    | one transistor, one capacitor |
| **speed**             | very fast                  | about a hundred times slower  |
| **size and price**    | large and expensive        | small and cheap               |
| **without power**     | forgets at once            | forgets in a moment           |

---

## Part 2: The way to a cell

The cells stand in rows and columns, like the squares of a chessboard. A chip has thousands of rows.

To find a cell, you need the number of its row and its column. Look at a small one with four rows. Two bits are enough to number them: 00, 01, 10 and 11. A circuit called decoder turns this number into one wire that is on:

![Figure](img/WEEK009-FIG02.svg)

*The number `10` turns on row 2, and no other row.*

The decoder is made of AND gates. The gate for row 2 gives 1 only if the first bit is 1 **and** the second one is not. Each row has such a gate, and each one waits for its own number.

With each further bit of the number you can reach twice as many rows. That is the same rule as in chapter 3, seen from another side.

---

## Part 3: Bytes and addresses

Your program does not see rows and columns. The memory gives it a simpler view: one long street of bytes. Each byte has a number, its address. The first byte has address 0.

![Figure](img/WEEK009-FIG03.svg)

*Eight bytes of memory. Above are the contents, below the addresses.*

Please look at this picture until the difference is completely clear, because most mistakes in this book will come from here:

- The **address** says *where* something is. It never changes.
- The **contents** say *what* is there. They can change at any time.

At address `0x1000` lies the number `0x54`. The two numbers have nothing to do with each other. But an address is itself a number. So you can keep an address in a register, calculate with it, and even store it in memory. A number that is used as an address is called a pointer, because it points at something.

An address always means a whole byte. There is no address for a single bit. If you want one bit, you must read its byte and look into it.

How many addresses are there? With 32 bits you can count 4,294,967,296 bytes, which is 4 GiB. When computers got more memory, 32 bits were not enough. That is the main reason why today’s processors have registers with 64 bits, and why ours is called x**64**.

| **Name** | **short** | **Bytes**     |
| -------- | --------- | ------------- |
| kibibyte | KiB       | 1,024         |
| mebibyte | MiB       | 1,048,576     |
| gibibyte | GiB       | 1,073,741,824 |

Each is 1,024 times the one before. 1,024 is 2<sup>10</sup>, and so a round number for a machine that counts with two digits. In daily life people say KB, MB and GB for both, and sometimes they mean 1,000 and sometimes 1,024.

---

## Part 4: Numbers with several bytes

A byte holds only 255. What about `0x12345678`? It needs four bytes: 12, 34, 56 and 78. Four bytes have four addresses. In which order do they lie?

> **Stop and predict**
>
> The number `0x12345678` is stored at address `0x2000`. Which byte lies at `0x2000` itself?
>
> My answer: \_\_\_\_\_\_\_\_

![Figure](img/WEEK009-FIG04.svg)

*`0x12345678` in memory. The lowest byte comes first.*

The **lowest** byte comes first. This is called little-endian, because the little end is at the front. It looks backwards to us, but only because we write numbers with the large end first.

There is a good reason for it. The byte at the address itself is always worth 1, the next one 256, and so on. So if a small number like 42 lies in four bytes, `2A 00 00 00`, you can read one byte, two or four from the same address, and you always get 42.

The processor turns the bytes around while it reads and writes. In the register you never see it. You only see it when you look at memory byte by byte, for example in a dump. Then remember this page.

---

## Part 5: Bytes have no meaning

Here are four bytes: `48 61 6C 6F`. What are they?

| **If you read them as**        | **you get**             |
| ------------------------------ | ----------------------- |
| letters                        | Halo                    |
| one number with four bytes     | 1869373768              |
| two numbers with two bytes     | 24904 and 28524         |
| a color with red, green, blue  | a dark blue-gray        |
| instructions for the processor | something without sense |

All answers are right. The bytes do not know what they are. There is no label at them. **The meaning lies in the program that reads them.** If a program reads letters as a number, it gets a number. It gets no warning.

That is a great freedom, and a great danger. In languages such as Python, the language watches over the meaning of each value. In assembler nobody watches but you.

---

## Part 6: The code of this lesson

The program stores `0x12345678` in memory and then looks at each byte alone.

**`WEEK009/bytes.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

BYTES                         equ 4                             ; bytes in the number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dd        0x12345678                                          ; a number with four bytes
Text:
  db        "Number + %d holds %02X", 10, 0                     ; line for one byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows four bytes of memory.
;
; @details rbx counts from byte 0 to byte 3.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with byte 0
.main_Next:
  lea       rax, [Number]                                       ; load address of the number
  movzx     r8d, byte [rax+rbx]                                 ; load one byte
  mov       edx, ebx                                            ; load its place
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, BYTES                                          ; compare with the end
  jne       .main_Next                                          ; repeat for all bytes
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `sub`: subtracts (chapter 15)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `lea`: calculates an address (chapter 19)
> - `movzx`: copies a small number into a larger register (chapter 13)
> - `mov`: copies a number (chapter 12)
> - `call`: goes to a function (chapter 25)
> - `inc`: adds 1 (chapter 15)
> - `cmp`: compares two numbers (chapter 22)
> - `jne`: jumps if they were different (chapter 22)
> - `add`: adds (chapter 15)
> - `pop`: takes a number from the stack (chapter 24)
> - `ret`: goes back from a function (chapter 12)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 bytes.asm
PS> gcc bytes.obj -o bytes.exe
PS> .\bytes.exe
Number + 0 holds 78
Number + 1 holds 56
Number + 2 holds 34
Number + 3 holds 12
```

The square brackets mean *the contents of memory at this address*. `[rax+rbx]` adds two registers and reads the byte that lies there. With `rbx` from 0 to 3, the program walks through the four bytes.

> **Try it**
>
> Change the number to `0x2A`. Which four lines do you expect? Then try `0xCAFE`.

---

## Part 7: Common mistakes

- **Mixing up address and contents.** Ask yourself each time: is this number a place, or is it what lies at the place?
- **Turning the bits around too.** Only the order of the bytes changes. Inside a byte nothing is turned.
- **“A dword lies at 100, so the next one is at 101.”** It is at 104, because the first one covers 100, 101, 102 and 103.

See every line of the programs of this chapter at work in [WEEK009a.md](WEEK009a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Where and what

![Figure](img/WEEK009-FIG05.svg)

*Eight bytes of memory.*

1. Which byte lies at `0x2004`?
2. Which number is the dword at `0x2000`?
3. Which number is the word at `0x2004`?
4. Which number is the word at `0x2006`?

### 2. Put numbers into memory

Write the bytes in the order in which they lie in memory.

| **Number**        | **Bytes** |
| ----------------- | --------- |
| the word `0x0140` |           |
| the dword 1,000   |           |
| the word 255      |           |

### 3. Be the decoder

A decoder gets three bits. How many rows can it choose from? Which bits choose row 5? How many bits does a decoder for 4,096 rows need?

### 4. A street of numbers

A list of dwords begins at address `0x3000`. The first one is number 0. At which address lie the numbers 1, 2 and 5? Which number of the list lies at `0x3020`?

### 5. How much memory?

An old game shows a picture with 320 × 200 points and one byte for each. How many bytes is that? Your screen has 1,920 × 1,080 points with four bytes each. How many bytes is that, and how many MiB, roughly?

### 6. For the game

A map of our game lies in a file with the ending WAD. This is how such a file begins. The first four bytes are letters, and then two dwords follow:

```powershell
00000000  49 57 41 44 0A 00 00 00  0C 10 00 00              IWAD........
```

The first dword says how many parts the file has. The second one says at which place the list of the parts begins. Find both numbers.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. What holds the bit in a cell of main memory?
2. Why must main memory be refreshed?
3. How many rows can a decoder with 10 bits choose from?
4. What is a pointer?
5. How does the number `0x0000ABCD` lie in memory? Write the four bytes in order.
6. A dword lies at address `0x30`. At which address lies its highest byte?
7. *Chapter 7:* What happens in a flip-flop when the clock goes up?
8. *Chapter 6:* What is 255 + 1 in one byte?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK009`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK009
```

| Program | What it does |
| --- | --- |
| [bytes.asm](bytes.asm) | Shows in which order the bytes of a number lie in memory. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 bytes.asm
PS> gcc bytes.obj -o bytes.exe
PS> .\bytes.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK009a.md](WEEK009a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [08-memory.pdf](../textbook/steps/08-memory.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Main memory keeps each bit as a tiny charge that must be refreshed.
2. Every byte has its own address.
3. The lowest byte of a number stands first, and this is called little-endian.
4. Memory does not know what its bytes mean.
5. The instruction decides how the bytes are read.

---

## Glossary

|                            |                                                              |
| -------------------------- | ------------------------------------------------------------ |
| **main memory, RAM, DRAM** | The large memory of the computer. It keeps bits as charge.   |
| **capacitor**              | A part that can hold charge.                                 |
| **refresh**                | Reading and writing back all cells before their charge is lost. |
| **decoder**                | A circuit that turns a number into one wire that is on.      |
| **address**                | The number of a byte in memory.                              |
| **pointer**                | A number that is used as an address.                         |
| **little-endian**          | The lowest byte of a number comes first in memory.           |

---

## Additional Resources

- [Slides of this week](WEEK009-SLIDES.pdf)
- [Every step in GDB](WEEK009a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/08-memory.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 8](../WEEK008/WEEK008.md) | [All weeks](../README.md#syllabus) | [Week 10](../WEEK010/WEEK010.md)
