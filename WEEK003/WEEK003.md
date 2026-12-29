# Week 3: Binary: Counting with Two Digits and Naming the Bits of a Byte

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

- Read a binary number
- Write any number in binary
- Say how many numbers fit into 8, 16, 32 and 64 bits
- Name the bits of a byte

This week belongs to **Chapter 3: Binary: counting with two digits** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 2

Last week was about *Electricity and Switches: How a Transistor Becomes a One and a Zero*. You should be able to explain these sentences in your own words:

- Electricity is moving electrons
- A transistor is a switch that is moved by a voltage
- A bit is one of two states, not a thing
- Two states are easy to tell apart, even when the wire is noisy
- Switching costs energy, and that is why processors get hot

---

One bit can say yes or no. That is not much. But several bits together can say a lot, if we agree on what they mean. In this chapter we agree that they mean a number.

---

## Part 1: What a number really is

Look at the number 507. You read it at once, but what do you do? The 5 is not worth five. It is worth five hundred, because of its **place**:

|                        |     |     |     |
| ---------------------- | --- | --- | --- |
| **value of the place** | 100 | 10  | 1   |
| **digit**              | 5   | 0   | 7   |
| **together**           | 500 | 0   | 7   |

500 + 0 + 7 = 507. Each place is worth ten times as much as the place to its right. It is ten because we have ten digits, from 0 to 9. And we have ten digits because we have ten fingers. There is no deeper reason.

A bit has only two states. So we have two digits, 0 and 1, and each place is worth **two** times as much as the place to its right. This is the binary system.

|                 |     |     |     |     |     |     |     |     |
| --------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| **place value** | 128 | 64  | 32  | 16  | 8   | 4   | 2   | 1   |
| **bit**         | 0   | 0   | 1   | 0   | 1   | 0   | 1   | 0   |

Take the places with a 1 and add them: 32 + 8 + 2 = 42. So `00101010` in binary is the number 42. The number is the same. Only the way of writing it is different, as “42” and “forty-two” are the same number.

---

## Part 2: Counting

In our usual system, 9 is the last digit. After it we write a 0 and carry a 1 to the next place: 10. In binary, 1 is already the last digit. So this happens much more often:

![Figure](img/WEEK003-FIG01.svg)

Go down the last column of bits with your finger: 0, 1, 0, 1. It changes at every step. The column next to it changes at every second step, the next one at every fourth, and then at every eighth. That is what the place values mean.

---

## Part 3: From binary to our numbers

Write the place values above the bits, and add those with a 1.

> **Stop and predict**
>
> Which number is `01100101`?
>
> |                 |     |     |     |     |     |     |     |     |
> | --------------- | --- | --- | --- | --- | --- | --- | --- | --- |
> | **place value** | 128 | 64  | 32  | 16  | 8   | 4   | 2   | 1   |
> | **bit**         | 0   | 1   | 1   | 0   | 0   | 1   | 0   | 1   |
>
> My answer: \_\_\_\_\_\_\_\_

64 + 32 + 4 + 1 = 101.

---

## Part 4: From our numbers to binary

There are two ways, and both always work.

**The way from the left.** Take the largest place value that fits, write a 1, and go on with the rest. For 42:

| **Place** | **Does it fit into the rest?** | **Bit** |
| --------- | ------------------------------ | ------- |
| 128       | no, the rest is 42             | 0       |
| 64        | no                             | 0       |
| 32        | yes, 10 is left                | 1       |
| 16        | no                             | 0       |
| 8         | yes, 2 is left                 | 1       |
| 4         | no                             | 0       |
| 2         | yes, 0 is left                 | 1       |
| 1         | no                             | 0       |

Read the bits from top to bottom: `00101010`.

**The way from the right.** Divide by 2 again and again, and write down what is left over. What is left over is the next bit, beginning at the right:

| **divide** | **result** | **left over** |
| ---------- | ---------- | ------------- |
| 42 / 2     | 21         | 0             |
| 21 / 2     | 10         | 1             |
| 10 / 2     | 5          | 0             |
| 5 / 2      | 2          | 1             |
| 2 / 2      | 1          | 0             |
| 1 / 2      | 0          | 1             |

Read the last column from **bottom to top**: `101010`. Zeros in front change nothing, just as 007 is 7.

Why does this work? If a number is odd, its last bit must be 1, because all other places are even. Dividing by 2 moves every bit one place to the right. So the next bit becomes the last one, and you can ask the same question again.

---

## Part 5: Bytes

Bits are too small to work with one by one. So the computer always moves them in groups. The most important group has eight bits and is called a byte.

How many different bytes are there? One bit has 2 states. Each further bit doubles them, because everything from before can go with a 0 or with a 1:

> 2 × 2 × 2 × 2 × 2 × 2 × 2 × 2 = 256

The smallest is `00000000`, which is 0. The largest is `11111111`, which is 255. It is not 256, because 0 is one of them.

There are larger groups too. You will meet them in every program:

| **Name** | **Bytes** | **Bits** | **Largest number**         |
| -------- | --------- | -------- | -------------------------- |
| byte     | 1         | 8        | 255                        |
| word     | 2         | 16       | 65,535                     |
| dword    | 4         | 32       | 4,294,967,295              |
| qword    | 8         | 64       | 18,446,744,073,709,551,615 |

`dword` stands for *double word* and `qword` for *quad word*, four words. The names come from the 1970s, when processors worked with 16 bits at a time.

You can feel these limits in old games. A counter in one byte goes to 255 and then starts at 0 again. What happens at that moment, you will see in chapter 6.

---

## Part 6: Names for bits

We count the bits of a byte from the right, and we begin with 0:

![Figure](img/WEEK003-FIG02.svg)

*The byte 42. Bits 1, 3 and 5 are set.*

Beginning with 0 looks strange, but it is practical. The number of a bit then tells you its value: bit 5 is worth 2 × 2 × 2 × 2 × 2, five times a 2, which is 32. Mathematicians write 2<sup>5</sup>.

- Bit 0 is the lowest bit. It says if the number is odd.
- Bit 7 is the highest bit of a byte. It is worth the most.

A bit that is 1 is called *set*, and a bit that is 0 is called *clear*.

---

## Part 7: In your source code

NASM understands binary. Put `0b` in front, and `_` where you want a gap for your eyes. These three lines make exactly the same bytes:

```nasm
  mov       eax, 42
  mov       eax, 0b00101010
  mov       eax, 0b0010_1010
```

---

## Part 8: The code of this lesson

This program shows the eight bits of 42, exactly as they stand in the processor.

**`WEEK003/binary.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 42                            ; number to show
BITS_OF_BYTE                  equ 8                             ; bits in one byte

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Start:
  db        "%d is ", 0                                         ; words before the bits
Text_Bit:
  db        "%d", 0                                             ; one bit
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the eight bits of a number.
;
; @details It always looks at the highest bit, and then moves all bits one place to the left.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, NUMBER                                         ; load the number
  mov       r12d, BITS_OF_BYTE                                  ; load the number of bits
  lea       rcx, [Text_Start]                                   ; load address of the words
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show both
.main_Next:
  mov       edx, ebx                                            ; copy the number
  shr       edx, 7                                              ; move the highest bit down
  and       edx, 1                                              ; keep only this bit
  lea       rcx, [Text_Bit]                                     ; load address of the text
  call      printf                                              ; show the bit
  shl       ebx, 1                                              ; move all bits to the left
  dec       r12d                                                ; count down
  jnz       .main_Next                                          ; repeat for all bits
  lea       rcx, [Text_End]                                     ; load address of the new line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `sub`: subtracts (chapter 15)
> - `mov`: copies a number (chapter 12)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `shr`: moves all bits to the right (chapter 21)
> - `and`: keeps some bits and clears the others (chapter 21)
> - `shl`: moves all bits to the left (chapter 21)
> - `dec`: subtracts 1 (chapter 15)
> - `jnz`: jumps if they were different (chapter 22)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `add`: adds (chapter 15)
> - `pop`: takes a number from the stack (chapter 24)
> - `ret`: goes back from a function (chapter 12)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 binary.asm
PS> gcc binary.obj -o binary.exe
PS> .\binary.exe
42 is 00101010
```

It uses a trick that you can do with paper too. It looks only at the bit on the far left. Then it moves all bits one place to the left, so the next one is there. After eight times it has seen them all.

> **Try it**
>
> Change the 42 behind `NUMBER` to 101 and run the program. Then try 255, 0 and 1. What do you expect for 256? Try it, and think about why.

For 256 the program shows `00000000`. The number needs a ninth bit, and the program only looks at eight.

---

## Part 9: Common mistakes

- **Reading from the wrong side.** The lowest place is always at the right, in binary as in our usual numbers.
- **Saying “ten” to `10`.** In binary, `10` is two. Say “one zero”.
- **Thinking that 8 bits go up to 256.** There are 256 values, but the largest one is 255.

See every line of the programs of this chapter at work in [WEEK003a.md](WEEK003a.md).

---

## Part 10: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Write in binary

Use eight bits. Do two of them with the way from the left, and the others with the way from the right.

| **Number** | **Binary** |
| ---------- | ---------- |
| 5          |            |
| 19         |            |
| 57         |            |
| 99         |            |
| 200        |            |

### 2. Read binary

| **Binary** | **Number** |
| ---------- | ---------- |
| `00001111` |            |
| `10000000` |            |
| `01010101` |            |
| `11110000` |            |

### 3. Name the bits

The byte is `00100110`. Which bits are set? Give their numbers, and say what each of them is worth. Which number is the byte?

### 4. How many bits?

You want to count from 0 to the given number. How many bits do you need at least?

| **Up to** | **Bits** |
| --------- | -------- |
| 10        |          |
| 100       |          |
| 1,000     |          |

### 5. For the game

Every number of a game needs a place that is large enough, but not wasteful. Choose byte, word or dword.

| **What**                             | **Smallest size that fits** |
| ------------------------------------ | --------------------------- |
| health, from 0 to 200                |                             |
| score, up to 1,000,000               |                             |
| the place of a wall, up to 32,000    |                             |
| one of 90 kinds of enemies           |                             |
| the money of a player, up to 100,000 |                             |

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 11: Review

1. Which number is `00010011`?
2. Write 77 in binary with eight bits.
3. How can you see at once that a binary number is odd?
4. How many different values can 10 bits have?
5. How much is bit 6 worth?
6. What happens to a binary number when you write a 0 at its right end?
7. *Chapter 2:* What is a bit in a wire really?

---

## Part 12: The Programs of This Week

All programs of this chapter lie in the folder `WEEK003`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK003
```

| Program | What it does |
| --- | --- |
| [binary.asm](binary.asm) | Shows a number the way it stands in the machine. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 binary.asm
PS> gcc binary.obj -o binary.exe
PS> .\binary.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK003a.md](WEEK003a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [03-binary.pdf](../textbook/steps/03-binary.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Each place in binary is worth twice as much as the one to its right.
2. A byte has 8 bits and 256 different values.
3. Bit 0 is the lowest bit, at the right.
4. One more bit doubles the number of values.
5. NASM reads binary numbers that begin with 0b.

---

## Glossary

|                        |                                                              |
| ---------------------- | ------------------------------------------------------------ |
| **binary**             | The way of writing numbers with two digits. Each place is worth twice as much as the next. |
| **byte**               | Eight bits. It can hold a number from 0 to 255.              |
| **word, dword, qword** | Groups of 2, 4 and 8 bytes.                                  |
| **lowest bit**         | Bit 0, at the right end. It is worth 1.                      |
| **highest bit**        | The bit at the left end. It is worth the most.               |

---

## Additional Resources

- [Slides of this week](WEEK003-SLIDES.pdf)
- [Every step in GDB](WEEK003a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/03-binary.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 2](../WEEK002/WEEK002.md) | [All weeks](../README.md#syllabus) | [Week 4](../WEEK004/WEEK004.md)
