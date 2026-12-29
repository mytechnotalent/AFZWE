# Week 4: Hex: Binary for People and Reading a Memory Dump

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

- Read and write hex numbers
- Turn hex into binary without calculating
- Read a dump of memory

This week belongs to **Chapter 4: Hex: binary for people** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 3

Last week was about *Binary: Counting with Two Digits and Naming the Bits of a Byte*. You should be able to explain these sentences in your own words:

- Each place in binary is worth twice as much as the one to its right
- A byte has 8 bits and 256 different values
- Bit 0 is the lowest bit, at the right
- One more bit doubles the number of values
- NASM reads binary numbers that begin with 0b

---

Binary is right for the machine, but bad for people. Try to compare these two numbers:

> 11111111000011111010110000010000<br>11111111000011110010110000010000

They are different, but it takes a while to see where. Our usual numbers are short, but they hide the bits: who can see that 4,279,217,168 is the first one? We need a way of writing that is short *and* shows the bits. It is called hex.

---

## Part 1: Sixteen digits

Take the bits in groups of four. Four bits can have 2 × 2 × 2 × 2 = 16 states. If we had sixteen digits, one digit could stand for each group.

We have only ten. So we borrow six letters: A is 10, B is 11, C is 12, D is 13, E is 14 and F is 15. They are digits now, not letters.

![Figure](img/WEEK004-FIG01.svg)

This table is worth learning by heart. It is the only thing in this book of which I say that. Four lines are enough to begin with: `0` is `0000`, `5` is `0101`, `A` is `1010` and `F` is `1111`. The others you can work out from them.

Hex is short for *hexadecimal*, and that means “sixteen”. A group of four bits is called a nibble. A byte has two nibbles, so **a byte is always exactly two hex digits**.

---

## Part 2: From binary to hex, and back

There is nothing to calculate. Cut the bits into groups of four, from the right, and look up each group:

![Figure](img/WEEK004-FIG02.svg)

*42 is `00101010` in binary and `2A` in hex.*

It works backwards too. `F0` is `1111 0000`. You can see at once that the upper four bits are set and the lower four are clear. That is why programmers love hex: each digit is a small window to four bits.

Here are the two long numbers from the beginning: `FF0FAC10` and `FF0F2C10`. Now the difference jumps out. It is one digit, `A` against `2`, which is `1010` against `0010`. So one single bit is different.

---

## Part 3: The value of a hex number

Hex is also a system with places. Each place is worth sixteen times as much as the place to its right:

|                 |      |     |        |        |
| --------------- | ---- | --- | ------ | ------ |
| **place value** | 4096 | 256 | 16     | 1      |
| **`2A`**        |      |     | 2      | A = 10 |
| **`1F4`**       |      | 1   | F = 15 | 4      |

`2A` is 2 × 16 + 10 = 42.

`1F4` is 1 × 256 + 15 × 16 + 4 = 256 + 240 + 4 = 500.

From our numbers to hex, divide by 16 and keep what is left over, just as you did with 2. For 500: 500 / 16 is 31, and 4 is left. 31 / 16 is 1, and 15 is left, which is `F`. Then 1 is left. From the last to the first: `1F4`.

---

## Part 4: How to write it

Is `10` ten, two or sixteen? Nobody can know. So we say which system we mean:

| **You write** | **It means**                       | **Its value** |
| ------------- | ---------------------------------- | ------------- |
| `10`          | our usual system, called *decimal* | ten           |
| `0b10`        | binary                             | two           |
| `0x10`        | hex                                | sixteen       |

The `x` in `0x` comes from he**x**. Large and small letters are the same: `0x2a` is `0x2A`.

Some hex numbers come up all the time. After a while you will know them like old friends:

| **hex**      | **decimal**   | **why it is important**            |
| ------------ | ------------- | ---------------------------------- |
| `0xFF`       | 255           | the largest byte                   |
| `0x100`      | 256           | one more than a byte can hold      |
| `0x400`      | 1,024         | one kibibyte, KiB                  |
| `0x1000`     | 4,096         | one page of memory, see chapter 11 |
| `0xFFFF`     | 65,535        | the largest word                   |
| `0x10000`    | 65,536        | 64 KiB                             |
| `0xFFFFFFFF` | 4,294,967,295 | the largest dword                  |

---

## Part 5: Reading a dump

When programmers look into memory, they see a dump: rows of bytes in hex. It always has the same three parts. This is a real one:

```powershell
00000000  54 68 65 20 74 6F 6F 6C  73 20 77 6F 72 6B 2E 0A   The tools work..
```

On the left stands the address of the first byte of the row, also in hex. In the middle are sixteen bytes. On the right are the same bytes again, shown as letters. A byte that is no letter is shown as a point.

Every letter has a number. `T` is `0x54`, `h` is `0x68` and a space is `0x20`. You will learn more about that in chapter 35. For now, notice that memory holds only bytes. If they are letters, numbers or something else is not written anywhere.

> **Stop and predict**
>
> A color on the screen has three bytes: how much red, how much green and how much blue. The color `FF 00 00` is a bright red. Which color is `00 FF 00`, and which one is `FF FF FF`?
>
> My answer: \_\_\_\_\_\_\_\_

`00 FF 00` is bright green. `FF FF FF` has all three at their largest, and that is white. The green of the letters FV on the cover of this book is `3D FF 8B`.

---

## Part 6: The code of this lesson

This program shows 42 in hex. It does what you did on paper: it takes the upper four bits, looks up their digit, and does the same with the lower four.

**`WEEK004/hex.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 42                            ; number to show

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Digits:
  db        "0123456789ABCDEF"                                  ; the sixteen digits
Text:
  db        "%d is %c%c", 10, 0                                 ; line for number and digits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a number in hex.
;
; @details The upper four bits choose the first digit, and the lower four bits the second one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rax, [Digits]                                       ; load address of the digits
  mov       r10d, NUMBER                                        ; load the number
  shr       r10d, 4                                             ; keep the upper four bits
  movzx     r8d, byte [rax+r10]                                 ; load the first digit
  mov       r10d, NUMBER                                        ; load the number again
  and       r10d, 15                                            ; keep the lower four bits
  movzx     r9d, byte [rax+r10]                                 ; load the second digit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, NUMBER                                         ; load the number
  call      printf                                              ; show everything
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `sub`: subtracts (chapter 15)
> - `lea`: calculates an address (chapter 19)
> - `mov`: copies a number (chapter 12)
> - `shr`: moves all bits to the right (chapter 21)
> - `movzx`: copies a small number into a larger register (chapter 13)
> - `and`: keeps some bits and clears the others (chapter 21)
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `add`: adds (chapter 15)
> - `ret`: goes back from a function (chapter 12)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 hex.asm
PS> gcc hex.obj -o hex.exe
PS> .\hex.exe
42 is 2A
```

The line behind `Digits` is the table from the beginning of this chapter. The program finds a digit by its place in the row. Place 10 holds the `A`.

> **Try it**
>
> Change `NUMBER` to 255, to 16 and to 101. Write down what you expect before each run.

---

## Part 7: Common mistakes

- **Forgetting `0x`.** `mov eax, 10` and `mov eax, 0x10` are both allowed, and NASM can’t know which one you wanted.
- **Cutting from the left.** `101010` is `10 1010`, which is `2A`. Always begin at the right, and fill up with zeros at the left.
- **Reading `0x20` as twenty.** It is thirty-two. Say “two zero”.

See every line of the programs of this chapter at work in [WEEK004a.md](WEEK004a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Fill the table

Each row is one number in three ways of writing.

| **Decimal** | **Binary**  | **Hex** |
| ----------- | ----------- | ------- |
| 10          |             |         |
|             | `0001 1111` |         |
|             |             | `A0`    |
|             | `1011 1110` |         |
| 100         |             |         |

### 2. Count in hex

What comes next?

| **Number** | **Next number** |
| ---------- | --------------- |
| `0x0E`     |                 |
| `0x19`     |                 |
| `0xFF`     |                 |
| `0x1F`     |                 |
| `0x0FFF`   |                 |

### 3. Find the bit

`0x7A3F` and `0x7A1F` differ in a single bit. Which digit is different? Which bit is it, counted from the right, beginning with 0?

### 4. Read a dump

```powershell
00000010  48 65 6C 6C 6F 20 77 6F 72 6C 64 21              Hello world!
```

1. What is the address of the first byte?
2. At which address lies `77`?
3. Which byte is the space, and what is its address?
4. How many bytes does the text have?

### 5. For the game

Colors have three bytes: red, green and blue. Write them in hex.

| **Color**                               | **Red, green, blue** |
| --------------------------------------- | -------------------- |
| bright blue                             |                      |
| yellow, which is red and green together |                      |
| a red that is half as bright            |                      |
| a gray in the middle                    |                      |
| black                                   |                      |

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. Write `11010110` in hex.
2. Write `0x3C` in binary.
3. Which decimal number is `0x7F`?
4. Write 200 in hex.
5. How many hex digits does a qword have?
6. `0x80` has exactly one bit that is set. Which one?
7. *Chapter 3:* What is the largest number in 16 bits?
8. *Chapter 2:* What must happen at the gate, so that a transistor of the first kind is on?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK004`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK004
```

| Program | What it does |
| --- | --- |
| [hex.asm](hex.asm) | Shows a byte as two hex digits. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 hex.asm
PS> gcc hex.obj -o hex.exe
PS> .\hex.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK004a.md](WEEK004a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [04-hex.pdf](../textbook/steps/04-hex.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. One hex digit is exactly four bits.
2. Two hex digits are exactly one byte.
3. The digits A to F are worth 10 to 15.
4. 0x in front says that a number is hex.
5. Dumps are written in hex because every byte then has the same width.

---

## Glossary

|             |                                                              |
| ----------- | ------------------------------------------------------------ |
| **hex**     | The way of writing numbers with sixteen digits, from 0 to F. |
| **nibble**  | Four bits, one hex digit.                                    |
| **decimal** | Our usual way of writing numbers with ten digits.            |
| **dump**    | Bytes of memory, shown in hex.                               |

---

## Additional Resources

- [Slides of this week](WEEK004-SLIDES.pdf)
- [Every step in GDB](WEEK004a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/04-hex.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 3](../WEEK003/WEEK003.md) | [All weeks](../README.md#syllabus) | [Week 5](../WEEK005/WEEK005.md)
