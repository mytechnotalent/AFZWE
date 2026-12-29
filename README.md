![image](https://github.com/mytechnotalent/AFZWE/blob/main/AFZWE.png?raw=true)

<br>

---
**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:
1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

---

<br>

## FREE Reverse Engineering Self-Study Course [HERE](https://github.com/mytechnotalent/Reverse-Engineering)

<br>

# Today's Tutorial [December 29, 2026]
## Lesson 397: RP2350 ARM Assembler Course (Chapter 27: gpio.s Part 1 — GPIO_Config)
This lesson will teach GPIO config within the MCU.

-> Click [HERE](https://github.com/mytechnotalent/RP2350-ARM-ASM-Tutorial/blob/main/CHAPTER-27.md) to read the lesson and see the code.

<br>

# Assembler from Zero (Windows Edition)
A FREE comprehensive step-by-step x64 assembler course for Windows, from a light switch to your own 3D game engine. It is made for people who have never programmed. A 7th grader can follow it.

Two years, 104 weeks, one small step at a time. Every line of code is explained in words, and the programs run one instruction at a time in the debugger GDB, with all registers, all flags and the memory.

<br>

# FREE Book [Download](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)

The book has 73 chapters. For each chapter with programs there is a FREE extra book that goes through all of its programs step by step. When a program only repeats lines that you have already seen, it runs on by itself. A few lines cannot run, for example behind a crash on purpose: the extra book names them and explains them in words. You find the extra books in the folder [textbook/steps](https://github.com/mytechnotalent/AFZWE/tree/main/textbook/steps).

<br>

# Required Skills

Students need only the following items:

- **Basic Computer Use:** You can open a program, type a text, save a file, and find a folder.
- **Reading and Simple Math:** You can add, subtract, multiply and divide. Everything else is explained when it is needed.
- **Patience:** Type the programs yourself. Mistakes are a part of learning, and the course shows you how to find them.

You do **not** need to know any programming language.

<br>

# Hardware

- A computer with Windows 10 or Windows 11 (64 bit, Intel or AMD)
- About 3 GB of free space for the tools and this course
- A graphics card with OpenGL 3.3 for the 3D part. Nearly every computer of the last ten years has one.

<br>

# Development Environment Setup

Everything installs natively on Windows x64 and is free. [Week 1](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK001/WEEK001.md) explains each step slowly.

1. **NASM**, the assembler: get the installer for `win64` from [nasm.us](https://www.nasm.us). This course was tested with version 3.02.
2. **GCC and GDB**, the linker and the debugger: install [MSYS2](https://www.msys2.org). Then type this into its window with the name UCRT64:

```powershell
pacman -S mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-gdb
```

3. Add `C:\msys64\ucrt64\bin` and the folder of NASM to your `PATH`.
4. **Visual Studio Code**, the editor: [code.visualstudio.com](https://code.visualstudio.com), with the extension *x86 assembly syntax*.
5. **Ultimate Doom Builder**, the map editor, only from week 98 on: [github.com/UltimateDoomBuilder](https://github.com/UltimateDoomBuilder/UltimateDoomBuilder).

## Get the Course

Press *Code* and *Download ZIP* on this page. Unpack it, and give the folder the name `C:\AFZWE`. With [Git](https://git-scm.com/download/win) one line does the same:

```powershell
git clone https://github.com/mytechnotalent/AFZWE.git C:\AFZWE
```

## Example: Build, Run and Step Through Your First Program

```powershell
PS> cd C:\AFZWE\WEEK015
PS> nasm -f win64 first.asm
PS> gcc first.obj -o first.exe
PS> .\first.exe
PS> $LASTEXITCODE
42
```

Now look inside. This opens the program in GDB, and it stands still at the first line of `main`:

```powershell
PS> cd C:\AFZWE
PS> .\step.ps1 15 first
(gdb) stepi
(gdb) info registers
(gdb) quit
```

> If Windows does not let you start a script, type this once: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

<br>

# How the Repository Is Organized

| Folder or file | What it holds |
| --- | --- |
| `WEEK001` to `WEEK104` | One folder for each week: notebook, slides, and all programs of the week with their solutions |
| `WEEKnnn.md` | The notebook of the week: read this first |
| `WEEKnnna.md` | The second notebook: source code, every line in words, the way into GDB, and the steps |
| `WEEKnnn-SLIDES.pdf` | The slides of the week, also as pictures in `slides` |
| `textbook` | The FREE book, and the extra books in `steps` |
| `engine` | The 3D engine that you build from week 70 on |
| `lib`, `wads`, `72-items` | The library raylib, the game data, and the finished map of the course |
| `step.ps1` | Opens a program of a week in GDB |
| `make_code.ps1` | Makes the folder `C:\code` out of the weeks, exactly as the book uses it |
| `tools` | Builds and tests every program, and checks the style of the code |

The book works with the folder `C:\code` and has one folder for each *chapter*. The weeks have the same files. If you want to type each line exactly as it is printed in the book, make that folder first:

```powershell
PS> cd C:\AFZWE
PS> .\make_code.ps1
```

<br>

# Syllabus

## Week 1

Your Workshop: Installing NASM, GCC and an Editor and Running Your First Program

### Week 1 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK001/WEEK001-SLIDES.pdf)

### Week 1 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK001/WEEK001.md)

### Week 1a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK001/WEEK001a.md)

### Chapter 1: Your workshop

This chapter covers setting up a development environment on Windows x64 with NASM, GCC and VS Code, in addition to using the terminal to turn a text file into a program.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/01-workshop.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 2

Electricity and Switches: How a Transistor Becomes a One and a Zero

### Week 2 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK002/WEEK002-SLIDES.pdf)

### Week 2 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK002/WEEK002.md)

### Week 2a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK002/WEEK002a.md)

### Chapter 2: Electricity and switches

This chapter covers what electricity in a wire is and how a transistor works as a switch without a finger, down to the atoms.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/02-switches.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 3

Binary: Counting with Two Digits and Naming the Bits of a Byte

### Week 3 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK003/WEEK003-SLIDES.pdf)

### Week 3 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK003/WEEK003.md)

### Week 3a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK003/WEEK003a.md)

### Chapter 3: Binary: counting with two digits

This chapter covers counting with only two digits, converting between binary and decimal, and the names of the bits in a byte.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/03-binary.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 4

Hex: Binary for People and Reading a Memory Dump

### Week 4 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK004/WEEK004-SLIDES.pdf)

### Week 4 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK004/WEEK004.md)

### Week 4a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK004/WEEK004a.md)

### Chapter 4: Hex: binary for people

This chapter covers hexadecimal numbers, converting between hex and binary without calculating, and reading a dump of memory.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/04-hex.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 5

Gates: Building NOT and NAND from Transistors

### Week 5 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK005/WEEK005-SLIDES.pdf)

### Week 5 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK005/WEEK005.md)

### Week 5a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK005/WEEK005a.md)

### Chapter 5: Gates: switches that decide (Part 1 of 2)

This chapter covers building logic gates from transistors, reading truth tables, and making AND, OR and XOR from nothing but NAND.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/05-gates.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 6

Gates: Building Everything from NAND and Choosing with a Multiplexer

### Week 6 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK006/WEEK006-SLIDES.pdf)

### Week 6 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK006/WEEK006.md)

### Week 6a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK006/WEEK006a.md)

### Chapter 5: Gates: switches that decide (Part 2 of 2)

This chapter covers building logic gates from transistors, reading truth tables, and making AND, OR and XOR from nothing but NAND.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/05-gates.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 7

The Adder: How Gates Calculate and What a Carry Is

### Week 7 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK007/WEEK007-SLIDES.pdf)

### Week 7 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK007/WEEK007.md)

### Week 7a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK007/WEEK007a.md)

### Chapter 6: A machine that adds

This chapter covers adding binary numbers on paper, building a circuit that adds, and what happens when a result does not fit.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/06-adder.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 8

Registers and the Clock: How a Loop of Gates Remembers a Bit

### Week 8 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK008/WEEK008-SLIDES.pdf)

### Week 8 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK008/WEEK008.md)

### Week 8a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK008/WEEK008a.md)

### Chapter 7: A machine that remembers

This chapter covers a loop of gates that keeps a bit, the clock of a processor, and what a register is made of.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/07-remember.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 9

Memory: Addresses, Bytes and Little-Endian Order

### Week 9 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK009/WEEK009-SLIDES.pdf)

### Week 9 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK009/WEEK009.md)

### Week 9a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK009/WEEK009a.md)

### Chapter 8: Memory, byte by byte

This chapter covers how main memory keeps a bit, how an address finds its byte, and in which order the bytes of a number lie in memory.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/08-memory.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 10

The Processor: Parts, Instructions and the Three Steps Fetch, Decode, Execute

### Week 10 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK010/WEEK010-SLIDES.pdf)

### Week 10 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK010/WEEK010.md)

### Week 10a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK010/WEEK010a.md)

### Chapter 9: The processor, step by step (Part 1 of 2)

This chapter covers the parts of a processor, the steps fetch, decode and execute, and the sixteen registers.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/09-processor.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 11

The Processor: Jumping Another Way and the Sixteen Registers

### Week 11 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK011/WEEK011-SLIDES.pdf)

### Week 11 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK011/WEEK011.md)

### Week 11a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK011/WEEK011a.md)

### Chapter 9: The processor, step by step (Part 2 of 2)

This chapter covers the parts of a processor, the steps fetch, decode and execute, and the sixteen registers.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/09-processor.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 12

Speed: Caches, Pipelines and Why Memory Is Slow

### Week 12 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK012/WEEK012-SLIDES.pdf)

### Week 12 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK012/WEEK012.md)

### Week 12a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK012/WEEK012a.md)

### Chapter 10: Why memory is slow and processors are fast

This chapter covers why main memory is slow, what a cache does, and how a processor works on many instructions at once.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/10-speed.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 13

Windows, Memory and Your Program: Kernel, Processes and Virtual Memory

### Week 13 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK013/WEEK013-SLIDES.pdf)

### Week 13 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK013/WEEK013.md)

### Week 13a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK013/WEEK013a.md)

### Chapter 11: Windows, memory and your program (Part 1 of 2)

This chapter covers what an operating system does, how virtual addresses become real places, and what lies in the sections, on the stack and on the heap.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/11-system.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 14

Windows, Memory and Your Program: The Stack, the Heap and Threads

### Week 14 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK014/WEEK014-SLIDES.pdf)

### Week 14 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK014/WEEK014.md)

### Week 14a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK014/WEEK014a.md)

### Chapter 11: Windows, memory and your program (Part 2 of 2)

This chapter covers what an operating system does, how virtual addresses become real places, and what lies in the sections, on the stack and on the heap.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/11-system.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 15

Your First Program: mov, ret and Building It Yourself

### Week 15 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK015/WEEK015-SLIDES.pdf)

### Week 15 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK015/WEEK015.md)

### Week 15a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK015/WEEK015a.md)

### Chapter 12: Your first program (Part 1 of 2)

This chapter covers writing, building and running a first program with mov and ret, and watching it one instruction at a time in GDB.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/12-first-program.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 16

Your First Program: Watching the Processor Work in GDB

### Week 16 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK016/WEEK016-SLIDES.pdf)

### Week 16 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK016/WEEK016.md)

### Week 16a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK016/WEEK016a.md)

### Chapter 12: Your first program (Part 2 of 2)

This chapter covers writing, building and running a first program with mov and ret, and watching it one instruction at a time in GDB.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/12-first-program.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 17

Registers: One Box, Many Names from rax down to al

### Week 17 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK017/WEEK017-SLIDES.pdf)

### Week 17 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK017/WEEK017.md)

### Week 17a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK017/WEEK017a.md)

### Chapter 13: Every register and all of its names

This chapter covers the names of all sixteen registers in every size, and what happens to the rest of a register when you write a part of it.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/13-registers.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 18

Encoding: How an Instruction Becomes Bytes

### Week 18 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK018/WEEK018-SLIDES.pdf)

### Week 18 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK018/WEEK018.md)

### Week 18a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK018/WEEK018a.md)

### Chapter 14: How an instruction becomes bytes

This chapter covers the bytes of an instruction, the ModRM byte, the REX byte, and writing a small program without the help of NASM.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/14-encoding.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 19

Adding and Subtracting: add, sub, inc, dec and neg

### Week 19 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK019/WEEK019-SLIDES.pdf)

### Week 19 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK019/WEEK019.md)

### Week 19a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK019/WEEK019a.md)

### Chapter 15: Adding and subtracting

This chapter covers adding and subtracting with registers and numbers, and what happens when a number leaves its box.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/15-add.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 20

Numbers Below Zero: Two's Complement, movsx and movzx

### Week 20 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK020/WEEK020-SLIDES.pdf)

### Week 20 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK020/WEEK020.md)

### Week 20a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK020/WEEK020a.md)

### Chapter 16: Numbers below zero

This chapter covers how a computer stores numbers below zero, and making a small number larger with movsx and movzx.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/16-negative.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 21

Flags: ZF, SF, CF and OF and How They Are Made

### Week 21 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK021/WEEK021-SLIDES.pdf)

### Week 21 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK021/WEEK021.md)

### Week 21a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK021/WEEK021a.md)

### Chapter 17: Flags: what the processor remembers about a result (Part 1 of 2)

This chapter covers the four most important flags, how the gates make them, and the difference between carry and overflow.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/17-flags.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 22

Flags: Who Changes Them and How to Read Them

### Week 22 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK022/WEEK022-SLIDES.pdf)

### Week 22 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK022/WEEK022.md)

### Week 22a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK022/WEEK022a.md)

### Chapter 17: Flags: what the processor remembers about a result (Part 2 of 2)

This chapter covers the four most important flags, how the gates make them, and the difference between carry and overflow.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/17-flags.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 23

Debugging with GDB: Breakpoints, Registers, Memory and Crashes

### Week 23 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK023/WEEK023-SLIDES.pdf)

### Week 23 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK023/WEEK023.md)

### Week 23a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK023/WEEK023a.md)

### Chapter 18: Looking inside with the debugger

This chapter covers starting a program in GDB, running it one instruction at a time, and finding the place where a program crashed.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/18-debugger.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 24

Reading and Writing Memory: Names, Addresses and Square Brackets

### Week 24 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK024/WEEK024-SLIDES.pdf)

### Week 24 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK024/WEEK024.md)

### Week 24a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK024/WEEK024a.md)

### Chapter 19: Reading and writing memory (Part 1 of 2)

This chapter covers putting numbers into memory with a name, and what the square brackets really mean.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/19-data.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 25

Reading and Writing Memory: Sizes, Alignment and Choosing a Place

### Week 25 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK025/WEEK025-SLIDES.pdf)

### Week 25 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK025/WEEK025.md)

### Week 25a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK025/WEEK025a.md)

### Chapter 19: Reading and writing memory (Part 2 of 2)

This chapter covers putting numbers into memory with a name, and what the square brackets really mean.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/19-data.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 26

Multiplying: imul, mul and Results in Two Registers

### Week 26 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK026/WEEK026-SLIDES.pdf)

### Week 26 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK026/WEEK026.md)

### Week 26a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK026/WEEK026a.md)

### Chapter 20: Multiplying and dividing (Part 1 of 2)

This chapter covers multiplying with imul and mul, dividing with div and idiv, and why a division by zero ends your program.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/20-multiply.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 27

Dividing: div, idiv, Remainders and Division by Zero

### Week 27 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK027/WEEK027-SLIDES.pdf)

### Week 27 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK027/WEEK027.md)

### Week 27a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK027/WEEK027a.md)

### Chapter 20: Multiplying and dividing (Part 2 of 2)

This chapter covers multiplying with imul and mul, dividing with div and idiv, and why a division by zero ends your program.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/20-multiply.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 28

Bits: and, or, xor, not and Masks

### Week 28 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK028/WEEK028-SLIDES.pdf)

### Week 28 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK028/WEEK028.md)

### Week 28a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK028/WEEK028a.md)

### Chapter 21: Bits: and, or, xor, not and shifts (Part 1 of 2)

This chapter covers working with single bits, masks and shifts, and storing several small things in one number.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/21-bits.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 29

Bits: Shifts and Several Things in One Number

### Week 29 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK029/WEEK029-SLIDES.pdf)

### Week 29 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK029/WEEK029.md)

### Week 29a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK029/WEEK029a.md)

### Chapter 21: Bits: and, or, xor, not and shifts (Part 2 of 2)

This chapter covers working with single bits, masks and shifts, and storing several small things in one number.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/21-bits.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 30

Comparing and Jumping: cmp and the Conditional Jumps

### Week 30 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK030/WEEK030-SLIDES.pdf)

### Week 30 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK030/WEEK030.md)

### Week 30a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK030/WEEK030a.md)

### Chapter 22: Comparing and jumping (Part 1 of 2)

This chapter covers comparing numbers with and without a sign, conditional jumps, and writing if, else, and and or in assembly language.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/22-jumps.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 31

Comparing and Jumping: If, Else, And, Or and Jumps That Cost Nothing

### Week 31 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK031/WEEK031-SLIDES.pdf)

### Week 31 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK031/WEEK031.md)

### Week 31a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK031/WEEK031a.md)

### Chapter 22: Comparing and jumping (Part 2 of 2)

This chapter covers comparing numbers with and without a sign, conditional jumps, and writing if, else, and and or in assembly language.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/22-jumps.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 32

Loops: Counting Up, Counting Down and Loops Inside Loops

### Week 32 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK032/WEEK032-SLIDES.pdf)

### Week 32 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK032/WEEK032.md)

### Week 32a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK032/WEEK032a.md)

### Chapter 23: Loops

This chapter covers repeating a part of a program, the four things every loop needs, and a loop inside a loop that draws a room.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/23-loops.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 33

The Stack: push and pop, Byte by Byte

### Week 33 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK033/WEEK033-SLIDES.pdf)

### Week 33 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK033/WEEK033.md)

### Week 33a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK033/WEEK033a.md)

### Chapter 24: The stack, byte by byte (Part 1 of 2)

This chapter covers what push and pop do in memory, making room on the stack, and what a stack overflow is.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/24-stack.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 34

The Stack: Your Own Room and Stack Overflow

### Week 34 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK034/WEEK034-SLIDES.pdf)

### Week 34 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK034/WEEK034.md)

### Week 34a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK034/WEEK034a.md)

### Chapter 24: The stack, byte by byte (Part 2 of 2)

This chapter covers what push and pop do in memory, making room on the stack, and what a stack overflow is.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/24-stack.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 35

Functions: call, ret and the Return Address

### Week 35 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK035/WEEK035-SLIDES.pdf)

### Week 35 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK035/WEEK035.md)

### Week 35a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK035/WEEK035a.md)

### Chapter 25: Functions: call and ret

This chapter covers writing and calling functions, the return address on the stack, and giving numbers to a function.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/25-functions.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 36

Frames: Local Variables and rbp as a Fixed Point

### Week 36 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK036/WEEK036-SLIDES.pdf)

### Week 36 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK036/WEEK036.md)

### Week 36a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK036/WEEK036a.md)

### Chapter 26: Frames: where a function keeps its things (Part 1 of 2)

This chapter covers giving a function room for its own numbers, using rbp as a fixed point, and how a list that is too long destroys what lies next to it.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/26-frames.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 37

Frames: The Chain, Pointers to Local Variables and Buffer Overflow

### Week 37 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK037/WEEK037-SLIDES.pdf)

### Week 37 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK037/WEEK037.md)

### Week 37a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK037/WEEK037a.md)

### Chapter 26: Frames: where a function keeps its things (Part 2 of 2)

This chapter covers giving a function room for its own numbers, using rbp as a fixed point, and how a list that is too long destroys what lies next to it.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/26-frames.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 38

The Windows x64 Calling Convention: Parameters and Registers

### Week 38 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK038/WEEK038-SLIDES.pdf)

### Week 38 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK038/WEEK038.md)

### Week 38a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK038/WEEK038a.md)

### Chapter 27: The rules for calling Windows (Part 1 of 2)

This chapter covers the rules for calling functions on Windows x64, the shadow space, and calling any function of the C library.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/27-convention.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 39

The Windows x64 Calling Convention: Alignment, Shadow Space and the C Library

### Week 39 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK039/WEEK039-SLIDES.pdf)

### Week 39 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK039/WEEK039.md)

### Week 39a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK039/WEEK039a.md)

### Chapter 27: The rules for calling Windows (Part 2 of 2)

This chapter covers the rules for calling functions on Windows x64, the shadow space, and calling any function of the C library.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/27-convention.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 40

Text on the Screen: printf, the Windows API and Color

### Week 40 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK040/WEEK040-SLIDES.pdf)

### Week 40 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK040/WEEK040.md)

### Week 40a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK040/WEEK040a.md)

### Chapter 28: Text on the screen

This chapter covers writing text with printf and straight through the Windows API, finding the length of a text, and writing in color.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/28-output.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 41

Input from the Keyboard: scanf, Lines of Text and Checking the Player

### Week 41 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK041/WEEK041-SLIDES.pdf)

### Week 41 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK041/WEEK041.md)

### Week 41a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK041/WEEK041a.md)

### Chapter 29: Input from the keyboard

This chapter covers the way of a key from the finger to the program, reading numbers with scanf, and reading a line without writing too much.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/29-input.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 42

Recursion: Functions That Call Themselves

### Week 42 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK042/WEEK042-SLIDES.pdf)

### Week 42 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK042/WEEK042.md)

### Week 42a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK042/WEEK042a.md)

### Chapter 30: Functions that call themselves

This chapter covers functions that call themselves, the smallest case, and following the way down and up on the stack.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/30-recursion.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 43

Project: Guess the Number, Your First Complete Game

### Week 43 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK043/WEEK043-SLIDES.pdf)

### Week 43 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK043/WEEK043.md)

### Week 43a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK043/WEEK043a.md)

### Chapter 31: Project: guess the number

This chapter covers planning and building a first complete game with random numbers, in small steps that always run.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/31-guess.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 44

Finding Mistakes Like a Professional: Seven Steps and Three Cases

### Week 44 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK044/WEEK044-SLIDES.pdf)

### Week 44 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK044/WEEK044.md)

### Week 44a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK044/WEEK044a.md)

### Chapter 32: Finding mistakes like a professional

This chapter covers finding mistakes with a method, conditional breakpoints, watchpoints, and a program that tests your program.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/32-bugs.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 45

Project: A Text Adventure, Planning a World as a Table

### Week 45 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK045/WEEK045-SLIDES.pdf)

### Week 45 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK045/WEEK045.md)

### Week 45a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK045/WEEK045a.md)

### Chapter 33: Project: a text adventure (Part 1 of 2)

This chapter covers building a text adventure with seven functions, a world that is stored in tables, and an engine that knows nothing about the world.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/33-adventure.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 46

Project: A Text Adventure, the Engine and the Loop of Every Game

### Week 46 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK046/WEEK046-SLIDES.pdf)

### Week 46 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK046/WEEK046.md)

### Week 46a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK046/WEEK046a.md)

### Chapter 33: Project: a text adventure (Part 2 of 2)

This chapter covers building a text adventure with seven functions, a world that is stored in tables, and an engine that knows nothing about the world.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/33-adventure.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 47

Arrays: One Name for a Thousand Numbers

### Week 47 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK047/WEEK047-SLIDES.pdf)

### Week 47 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK047/WEEK047.md)

### Week 47a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK047/WEEK047a.md)

### Chapter 34: Lists of numbers

This chapter covers storing many numbers in one list, finding each one with a calculation, and putting a map with rows and columns into memory.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/34-arrays.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 48

Text: ASCII, UTF-8, UTF-16 and Numbers as Letters

### Week 48 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK048/WEEK048-SLIDES.pdf)

### Week 48 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK048/WEEK048.md)

### Week 48a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK048/WEEK048a.md)

### Chapter 35: Text: ASCII, UTF-8 and UTF-16

This chapter covers ASCII, UTF-8 and UTF-16 bit by bit, changing and comparing texts, and turning a number into text.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/35-text.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 49

Structs: Offsets, Padding and Data That Knows What to Do

### Week 49 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK049/WEEK049-SLIDES.pdf)

### Week 49 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK049/WEEK049.md)

### Week 49a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK049/WEEK049a.md)

### Chapter 36: Structs: things with several parts

This chapter covers putting data of one thing together, empty bytes in a struct, and function pointers for the behavior of an enemy.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/36-structs.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 50

Pages: Virtual Memory and VirtualAlloc

### Week 50 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK050/WEEK050-SLIDES.pdf)

### Week 50 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK050/WEEK050.md)

### Week 50a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK050/WEEK050a.md)

### Chapter 37: Pages: asking Windows for memory

This chapter covers what an address really is, pages and their rights, asking Windows for memory, and a program that writes a program.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/37-pages.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 51

The Heap: malloc, free and Four Classic Mistakes

### Week 51 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK051/WEEK051-SLIDES.pdf)

### Week 51 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK051/WEEK051.md)

### Week 51a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK051/WEEK051a.md)

### Chapter 38: The heap

This chapter covers asking for memory while the program runs, a list that grows by itself, and four classic mistakes with memory.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/38-heap.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 52

Build Your Own Heap: A Tiny Allocator and a Label on Every Room

### Week 52 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK052/WEEK052-SLIDES.pdf)

### Week 52 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK052/WEEK052.md)

### Week 52a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK052/WEEK052a.md)

### Chapter 39: Build your own heap (Part 1 of 2)

This chapter covers writing a heap of your own, cutting and joining free pieces, and why games like to throw everything away at once.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/39-allocator.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 53

Build Your Own Heap: Taking Back, Holes and What Games Do

### Week 53 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK053/WEEK053-SLIDES.pdf)

### Week 53 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK053/WEEK053.md)

### Week 53a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK053/WEEK053a.md)

### Chapter 39: Build your own heap (Part 2 of 2)

This chapter covers writing a heap of your own, cutting and joining free pieces, and why games like to throw everything away at once.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/39-allocator.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 54

Files: Reading, Writing and Your Own Hex Viewer

### Week 54 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK054/WEEK054-SLIDES.pdf)

### Week 54 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK054/WEEK054.md)

### Week 54a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK054/WEEK054a.md)

### Chapter 40: Reading and writing files

This chapter covers writing data into a file and reading it again, looking into any file byte by byte, and keeping a high score.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/40-files.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 55

Linked Lists: Data That Points to Data

### Week 55 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK055/WEEK055-SLIDES.pdf)

### Week 55 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK055/WEEK055.md)

### Week 55a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK055/WEEK055a.md)

### Chapter 41: Linked lists, trees and hash tables (Part 1 of 2)

This chapter covers linked lists, trees and hash tables, and choosing the right form for your data.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/41-links.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 56

Trees and Hash Tables: Finding Things Quickly

### Week 56 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK056/WEEK056-SLIDES.pdf)

### Week 56 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK056/WEEK056.md)

### Week 56a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK056/WEEK056a.md)

### Chapter 41: Linked lists, trees and hash tables (Part 2 of 2)

This chapter covers linked lists, trees and hash tables, and choosing the right form for your data.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/41-links.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 57

Sorting: Insertion Sort and Counting Steps

### Week 57 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK057/WEEK057-SLIDES.pdf)

### Week 57 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK057/WEEK057.md)

### Week 57a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK057/WEEK057a.md)

### Chapter 42: Sorting, searching and speed (Part 1 of 2)

This chapter covers two very different ways to sort, counting the steps of a program, and finding a number among a million with twenty questions.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/42-sorting.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 58

Sorting: Quicksort, the Race and Binary Search

### Week 58 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK058/WEEK058-SLIDES.pdf)

### Week 58 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK058/WEEK058.md)

### Week 58a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK058/WEEK058a.md)

### Chapter 42: Sorting, searching and speed (Part 2 of 2)

This chapter covers two very different ways to sort, counting the steps of a program, and finding a number among a million with twenty questions.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/42-sorting.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 59

Floating-Point Numbers: Sign, Exponent and Fraction

### Week 59 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK059/WEEK059-SLIDES.pdf)

### Week 59 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK059/WEEK059.md)

### Week 59a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK059/WEEK059a.md)

### Chapter 43: Numbers with a point, bit by bit (Part 1 of 2)

This chapter covers numbers with a point bit by bit, calculating with the xmm registers, and why ten times 0.1 is not 1.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/43-floats.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 60

Floating-Point Numbers: xmm Registers, Rounding and Converting

### Week 60 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK060/WEEK060-SLIDES.pdf)

### Week 60 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK060/WEEK060.md)

### Week 60a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK060/WEEK060a.md)

### Chapter 43: Numbers with a point, bit by bit (Part 2 of 2)

This chapter covers numbers with a point bit by bit, calculating with the xmm registers, and why ten times 0.1 is not 1.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/43-floats.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 61

SSE: Four Numbers at Once and Alignment

### Week 61 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK061/WEEK061-SLIDES.pdf)

### Week 61 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK061/WEEK061.md)

### Week 61a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK061/WEEK061a.md)

### Chapter 44: Many numbers at once: SSE (Part 1 of 2)

This chapter covers calculating with four numbers in one instruction, data at the right address, and measuring how much faster a program became.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/44-sse.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 62

SSE: Horizontal Sums, Measuring Speed and Data That Fits

### Week 62 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK062/WEEK062-SLIDES.pdf)

### Week 62 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK062/WEEK062.md)

### Week 62a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK062/WEEK062a.md)

### Chapter 44: Many numbers at once: SSE (Part 2 of 2)

This chapter covers calculating with four numbers in one instruction, data at the right address, and measuring how much faster a program became.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/44-sse.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 63

Threads: A Second Worker and the Lost Steps

### Week 63 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK063/WEEK063-SLIDES.pdf)

### Week 63 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK063/WEEK063.md)

### Week 63a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK063/WEEK063a.md)

### Chapter 45: Several things at once: threads (Part 1 of 2)

This chapter covers starting a second thread, seeing how steps get lost, and protecting data with one single instruction.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/45-threads.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 64

Threads: Locks, Deadlocks and Loading While the Game Goes On

### Week 64 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK064/WEEK064-SLIDES.pdf)

### Week 64 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK064/WEEK064.md)

### Week 64a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK064/WEEK064a.md)

### Chapter 45: Several things at once: threads (Part 2 of 2)

This chapter covers starting a second thread, seeing how steps get lost, and protecting data with one single instruction.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/45-threads.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 65

Inside a Program File: The PE Format and the Linker

### Week 65 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK065/WEEK065-SLIDES.pdf)

### Week 65 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK065/WEEK065.md)

### Week 65a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK065/WEEK065a.md)

### Chapter 46: Inside a program file

This chapter covers the first bytes of a program file, what the linker does, and listing the sections of a program from inside.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/46-exe.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 66

A Window with raylib: Frames, Pixels and Coordinates

### Week 66 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK066/WEEK066-SLIDES.pdf)

### Week 66 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK066/WEEK066.md)

### Week 66a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK066/WEEK066a.md)

### Chapter 47: A window with raylib (Part 1 of 2)

This chapter covers opening a window with raylib, what happens sixty times per second, mixing colors, and drawing a picture from a list in memory.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/47-window.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 67

A Window with raylib: Colors, Layers and Pictures from Data

### Week 67 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK067/WEEK067-SLIDES.pdf)

### Week 67 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK067/WEEK067.md)

### Week 67a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK067/WEEK067a.md)

### Chapter 47: A window with raylib (Part 2 of 2)

This chapter covers opening a window with raylib, what happens sixty times per second, mixing colors, and drawing a picture from a list in memory.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/47-window.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 68

Time, Keys and Movement: The Same Speed on Every Computer

### Week 68 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK068/WEEK068-SLIDES.pdf)

### Week 68 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK068/WEEK068.md)

### Week 68a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK068/WEEK068a.md)

### Chapter 48: Time, keys and movement

This chapter covers moving things with a speed in pixels per second, asking for keys, timers, and a jump that is built out of two additions.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/48-time.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 69

Project: A 2D Game, the Map and the Walls

### Week 69 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK069/WEEK069-SLIDES.pdf)

### Week 69 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK069/WEEK069.md)

### Week 69a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK069/WEEK069a.md)

### Chapter 49: Project: a 2D game (Part 1 of 2)

This chapter covers building the complete 2D game Data Run out of small functions, with a map from letters, walls, guards and an end.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/49-game2d.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 70

Project: A 2D Game, Chips, Guards and the End

### Week 70 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK070/WEEK070-SLIDES.pdf)

### Week 70 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK070/WEEK070.md)

### Week 70a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK070/WEEK070a.md)

### Chapter 49: Project: a 2D game (Part 2 of 2)

This chapter covers building the complete 2D game Data Run out of small functions, with a map from letters, walls, guards and an end.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/49-game2d.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 71

The 3D Engine: The Plan, Many Files and the First Window

### Week 71 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK071/WEEK071-SLIDES.pdf)

### Week 71 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK071/WEEK071.md)

### Week 71a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK071/WEEK071a.md)

### Chapter 50: The plan of the engine

This chapter covers the whole plan of a 3D engine on one page, splitting a program into files, and a script that builds everything.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/50-engine.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 72

Angles, Sine and Cosine: One Number for Every Direction

### Week 72 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK072/WEEK072-SLIDES.pdf)

### Week 72 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK072/WEEK072.md)

### Week 72a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK072/WEEK072a.md)

### Chapter 51: Angles, sine and cosine from zero (Part 1 of 2)

This chapter covers directions as numbers, sine and cosine with a circle, and calculating both with nothing but plus and times.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/51-angles.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 73

Angles, Sine and Cosine: Calculating Them Yourself and Going Back

### Week 73 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK073/WEEK073-SLIDES.pdf)

### Week 73 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK073/WEEK073.md)

### Week 73a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK073/WEEK073a.md)

### Chapter 51: Angles, sine and cosine from zero (Part 2 of 2)

This chapter covers directions as numbers, sine and cosine with a circle, and calculating both with nothing but plus and times.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/51-angles.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 74

Vectors: Length, Dot Product and Cross Product

### Week 74 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK074/WEEK074-SLIDES.pdf)

### Week 74 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK074/WEEK074.md)

### Week 74a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK074/WEEK074a.md)

### Chapter 52: Vectors: arrows made of numbers

This chapter covers calculating with arrows, measuring their length, and finding out whether an enemy looks at you.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/52-vectors.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 75

Projection: Why Far Things Are Small

### Week 75 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK075/WEEK075-SLIDES.pdf)

### Week 75 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK075/WEEK075.md)

### Week 75a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK075/WEEK075a.md)

### Chapter 53: How 3D becomes a flat picture (Part 1 of 2)

This chapter covers turning a place in the world into a point on the screen, drawing a cube, and what the graphics card gets from you.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/53-projection.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 76

Projection: What Is Behind Us, a Cube and the Graphics Card

### Week 76 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK076/WEEK076-SLIDES.pdf)

### Week 76 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK076/WEEK076.md)

### Week 76a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK076/WEEK076a.md)

### Chapter 53: How 3D becomes a flat picture (Part 2 of 2)

This chapter covers turning a place in the world into a point on the screen, drawing a cube, and what the graphics card gets from you.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/53-projection.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 77

The WAD File: Header, Lumps and Directory

### Week 77 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK077/WEEK077-SLIDES.pdf)

### Week 77 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK077/WEEK077.md)

### Week 77a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK077/WEEK077a.md)

### Chapter 54: The WAD file and its lumps

This chapter covers how a WAD file is built byte by byte, reading its directory, and refusing files that lie to you.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/54-wad.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 78

The Map: Vertexes, Linedefs, Sidedefs, Sectors and Things

### Week 78 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK078/WEEK078-SLIDES.pdf)

### Week 78 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK078/WEEK078.md)

### Week 78a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK078/WEEK078a.md)

### Chapter 55: The map: points, lines, sides and sectors (Part 1 of 2)

This chapter covers the five lists of a map, reading them with one single function, and drawing the map from above and in 3D.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/55-map.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 79

The Map: From Above and Standing Up in 3D

### Week 79 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK079/WEEK079-SLIDES.pdf)

### Week 79 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK079/WEEK079.md)

### Week 79a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK079/WEEK079a.md)

### Chapter 55: The map: points, lines, sides and sectors (Part 2 of 2)

This chapter covers the five lists of a map, reading them with one single function, and drawing the map from above and in 3D.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/55-map.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 80

Colors, Patches and Textures: Pictures from 1993

### Week 80 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK080/WEEK080-SLIDES.pdf)

### Week 80 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK080/WEEK080.md)

### Week 80a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK080/WEEK080a.md)

### Chapter 56: Colors, patches and textures

This chapter covers how 256 colors can be enough, painting a picture from columns and posts, and sending it to the graphics card.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/56-textures.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 81

Walls: Corners, Triangles and Laying a Texture

### Week 81 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK081/WEEK081-SLIDES.pdf)

### Week 81 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK081/WEEK081.md)

### Week 81a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK081/WEEK081a.md)

### Chapter 57: Walls (Part 1 of 2)

This chapter covers what the graphics card wants to know about a corner, laying a picture on a wall, and the three pieces of a line.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/57-walls.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 82

Walls: Three Pieces and Doors That Need No Code

### Week 82 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK082/WEEK082-SLIDES.pdf)

### Week 82 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK082/WEEK082.md)

### Week 82a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK082/WEEK082a.md)

### Chapter 57: Walls (Part 2 of 2)

This chapter covers what the graphics card wants to know about a corner, laying a picture on a wall, and the three pieces of a line.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/57-walls.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 83

Floors and Ceilings: Convex Shapes and the Tree of Cuts

### Week 83 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK083/WEEK083-SLIDES.pdf)

### Week 83 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK083/WEEK083.md)

### Week 83a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK083/WEEK083a.md)

### Chapter 58: Floors and ceilings (Part 1 of 2)

This chapter covers what convex means, reading the BSP tree of a map, and cutting a shape along a line.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/58-floors.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 84

Floors and Ceilings: The Shape of a Leaf and Drawing It

### Week 84 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK084/WEEK084-SLIDES.pdf)

### Week 84 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK084/WEEK084.md)

### Week 84a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK084/WEEK084a.md)

### Chapter 58: Floors and ceilings (Part 2 of 2)

This chapter covers what convex means, reading the BSP tree of a map, and cutting a shape along a line.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/58-floors.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 85

Light and Shaders: A Program Inside the Graphics Card

### Week 85 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK085/WEEK085-SLIDES.pdf)

### Week 85 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK085/WEEK085.md)

### Week 85a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK085/WEEK085a.md)

### Chapter 59: Light and shaders

This chapter covers what a graphics card is, writing a small program for it, and building darkness, fog and night vision.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/59-shaders.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 86

Looking and Walking: Your Feet, Your Head, Your Mouse

### Week 86 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK086/WEEK086-SLIDES.pdf)

### Week 86 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK086/WEEK086.md)

### Week 86a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK086/WEEK086a.md)

### Chapter 60: Looking and walking

This chapter covers turning two keys into one number, walking from an angle, and reading the mouse.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/60-walk.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 87

Collision: Walls That Stop You and Stairs That Carry You

### Week 87 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK087/WEEK087-SLIDES.pdf)

### Week 87 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK087/WEEK087.md)

### Week 87a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK087/WEEK087a.md)

### Chapter 61: Walls that stop you, and stairs

This chapter covers finding the nearest place on a wall, deciding whether a body fits, sliding along walls, and falling.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/61-collision.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 88

Doors and Lifts: The Ray, a Straight Line That Asks Questions

### Week 88 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK088/WEEK088-SLIDES.pdf)

### Week 88 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK088/WEEK088.md)

### Week 88a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK088/WEEK088a.md)

### Chapter 62: Doors and lifts (Part 1 of 2)

This chapter covers finding what a straight line hits first, and moving doors and lifts with a small state machine.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/62-doors.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 89

Doors and Lifts: The Hand and Things That Move

### Week 89 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK089/WEEK089-SLIDES.pdf)

### Week 89 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK089/WEEK089.md)

### Week 89a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK089/WEEK089a.md)

### Chapter 62: Doors and lifts (Part 2 of 2)

This chapter covers finding what a straight line hits first, and moving doors and lifts with a small state machine.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/62-doors.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 90

Things: Flat Pictures That Always Face You

### Week 90 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK090/WEEK090-SLIDES.pdf)

### Week 90 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK090/WEEK090.md)

### Week 90a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK090/WEEK090a.md)

### Chapter 63: Things: pictures that face you (Part 1 of 2)

This chapter covers why a flat picture always faces you, a table of all kinds of things, and choosing one of eight pictures.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/63-things.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 91

Things: Eight Sides, Solid Bodies and New Things

### Week 91 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK091/WEEK091-SLIDES.pdf)

### Week 91 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK091/WEEK091.md)

### Week 91a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK091/WEEK091a.md)

### Chapter 63: Things: pictures that face you (Part 2 of 2)

This chapter covers why a flat picture always faces you, a table of all kinds of things, and choosing one of eight pictures.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/63-things.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 92

A Weapon: Aiming with Two Products

### Week 92 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK092/WEEK092-SLIDES.pdf)

### Week 92 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK092/WEEK092.md)

### Week 92a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK092/WEEK092a.md)

### Chapter 64: A weapon

This chapter covers finding out who is in the way of a bullet, weapons as rows of a table, and drawing flat pictures over the world.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/64-weapon.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 93

An Enemy That Thinks: Seven States, Eyes and Ears

### Week 93 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK093/WEEK093-SLIDES.pdf)

### Week 93 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK093/WEEK093.md)

### Week 93a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK093/WEEK093a.md)

### Chapter 65: An enemy that thinks (Part 1 of 2)

This chapter covers building a mind out of states, letting an enemy see, hear and forget, and giving the player a fair chance.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/65-enemy.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 94

An Enemy That Thinks: Hunting, Aiming and Pain

### Week 94 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK094/WEEK094-SLIDES.pdf)

### Week 94 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK094/WEEK094.md)

### Week 94a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK094/WEEK094a.md)

### Chapter 65: An enemy that thinks (Part 2 of 2)

This chapter covers building a mind out of states, letting an enemy see, hear and forget, and giving the player a fair chance.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/65-enemy.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 95

Health, Damage and the End of a Level

### Week 95 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK095/WEEK095-SLIDES.pdf)

### Week 95 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK095/WEEK095.md)

### Week 95a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK095/WEEK095a.md)

### Chapter 66: Health, damage and the end of a level

This chapter covers taking items, writing with pictures, and beginning, winning, losing and repeating a level.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/66-health.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 96

Sound and Music: Numbers That You Can Hear

### Week 96 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK096/WEEK096-SLIDES.pdf)

### Week 96 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK096/WEEK096.md)

### Week 96a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK096/WEEK096a.md)

### Chapter 67: Sound and music

This chapter covers how a sound becomes a list of numbers, reading a sound from a WAD, and playing music without waiting for it.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/67-sound.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 97

A Tour of the Real FighterVex: Reading a Large Program

### Week 97 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK097/WEEK097-SLIDES.pdf)

### Week 97 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK097/WEEK097.md)

### Week 97a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK097/WEEK097a.md)

### Chapter 68: A tour of the real FighterVex

This chapter covers finding your way in 23,000 lines of assembly language, a grid for large maps, and how four computers play in the same world.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/68-tour.pdf) to read the FREE extra book: all programs step by step in GDB.

## Week 98

Ultimate Doom Builder, OTEX and Freedoom: Setting Up Your Map Workshop

### Week 98 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK098/WEEK098-SLIDES.pdf)

### Week 98 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK098/WEEK098.md)

### Chapter 69: Ultimate Doom Builder, OTEX and Freedoom

This chapter covers setting up Ultimate Doom Builder, finding textures by their names, and what you may do with the work of others.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

## Week 99

A First Room: Four Clicks, One World

### Week 99 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK099/WEEK099-SLIDES.pdf)

### Week 99 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK099/WEEK099.md)

### Chapter 70: A first room

This chapter covers drawing a sector, setting height, light and textures, and playing your own map in your own engine.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

## Week 100

A Second Room: Connecting Rooms, a Door and a Window

### Week 100 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK100/WEEK100-SLIDES.pdf)

### Week 100 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK100/WEEK100.md)

### Chapter 71: A second room, a door and stairs (Part 1 of 2)

This chapter covers connecting two rooms, building a door with one action, stairs that you can walk up, and a window in a wall.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

## Week 101

A Second Room: Stairs and Finding What You Forget

### Week 101 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK101/WEEK101-SLIDES.pdf)

### Week 101 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK101/WEEK101.md)

### Chapter 71: A second room, a door and stairs (Part 2 of 2)

This chapter covers connecting two rooms, building a door with one action, stairs that you can walk up, and a window in a wall.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

## Week 102

Items and Enemies: Placing Things and a Fair Fight

### Week 102 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK102/WEEK102-SLIDES.pdf)

### Week 102 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK102/WEEK102.md)

### Chapter 72: Items, an enemy, light and the exit (Part 1 of 2)

This chapter covers placing weapons, ammunition, health and enemies, guiding the player with light, and building the exit.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

## Week 103

Light, the Exit and the Curve of a Level

### Week 103 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK103/WEEK103-SLIDES.pdf)

### Week 103 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK103/WEEK103.md)

### Chapter 72: Items, an enemy, light and the exit (Part 2 of 2)

This chapter covers placing weapons, ammunition, health and enemies, guiding the player with light, and building the exit.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

## Week 104

Testing the Map in Your Own Engine: The Last Step, and the First

### Week 104 Slides [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK104/WEEK104-SLIDES.pdf)

### Week 104 Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK104/WEEK104.md)

### Week 104a Notebook [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/WEEK104/WEEK104a.md)

### Chapter 73: Testing the map in your own engine

This chapter covers starting your engine from the editor, a program that checks a map, and testing a map like a professional.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/steps/73-testmap.pdf) to read the FREE extra book: all programs step by step in GDB.

<br>

# License

[MIT License](https://github.com/mytechnotalent/AFZWE/blob/main/LICENSE) for the course, the book and all programs by Kevin Thomas.

The game data and the library come from others and keep their own licenses. See [CREDITS.md](https://github.com/mytechnotalent/AFZWE/blob/main/CREDITS.md). The textures of OTEX are free to pass on, but not for commercial use. So this course stays free of charge.
