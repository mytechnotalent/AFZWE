# Week 11: The Processor: Jumping Another Way and the Sixteen Registers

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

- Name the parts of a processor and say what each one does
- Follow three real instructions byte by byte
- Name the sixteen registers
- Explain what `rip`, `rsp` and the flags are for

This week belongs to **Chapter 9: The processor, step by step** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 10

Last week was about *The Processor: Parts, Instructions and the Three Steps Fetch, Decode, Execute*. You should be able to explain these sentences in your own words:

- Instructions are numbers in memory
- Fetch gets the bytes, decode finds out what they mean, execute does it
- `rip` holds the address of the next instruction
- The processor only ever does one small thing after another

---

## Part 1: How a program can go another way

If `rip` always moved on to the next instruction, every program would run once from top to bottom. No game could work like that. But `rip` is just a register. What if an instruction writes a new address into it?

Then the next fetch happens there. That is a jump. With a jump back, the processor does the same instructions again. With a jump that happens only if a certain flag is set, it can decide. “Repeat” and “if” are not special abilities. Both are only a change of `rip`.

Two instructions work together for it. First, `cmp` subtracts two numbers and throws the result away. Only the flags stay. Then `je`, *jump if equal*, looks at one of the flags. If the result was zero, the numbers were equal, and `rip` gets the new address. You will use this in every program after chapter 22.

---

## Part 2: The sixteen registers

These are all the general registers that your processor has:

| **Number** | **Name**      | **What it is often used for**                                |
| ---------- | ------------- | ------------------------------------------------------------ |
| 0          | `rax`         | Results. A function gives its answer back in it.             |
| 1          | `rcx`         | Counting                                                     |
| 2          | `rdx`         | Second part of large results                                 |
| 3          | `rbx`         | Free. Functions must give it back unchanged.                 |
| 4          | `rsp`         | **Not free.** It holds the address of the top of the stack.  |
| 5          | `rbp`         | Free. Often marks the place of a function on the stack.      |
| 6, 7       | `rsi`, `rdi`  | Source and destination when bytes are copied                 |
| 8 to 15    | `r8` to `r15` | Free. They came later, with 64 bits, so they only have numbers. |

The numbers in the first column are the ones inside the instruction bytes. `eax` is the lower half of `rax`, so both have number 0. How that works, you will learn in chapter 13.

Three bits are only enough for eight registers. For `r8` to `r15` a fourth bit is needed. It lies in an extra byte before the instruction. That is a topic of chapter 14.

Two more are special:

- **`rip`** is changed by the processor itself, and by jumps. You can’t write `mov rip, 5`.
- **`rflags`** holds the flags. The most important ones are the zero flag, the carry flag, the sign flag and the overflow flag. See chapter 17.

For numbers with a decimal point there are sixteen more, `xmm0` to `xmm15`. They come in chapter 43.

---

## Part 3: Why only sixteen?

A register costs little. So why not a thousand? There are two reasons.

- Each instruction must say which registers it uses. For 16 you need four bits, for 1,000 you would need ten. All programs would become longer.
- The multiplexer that chooses a register would get larger. More gates in a row mean more delay, and the clock would have to beat more slowly.

So a processor has a few very fast places, and a lot of memory behind them. A large part of programming in assembler is to decide which numbers may lie on the table at the moment.

> **Look deeper**
>
> What does the processor do first after you press the power button? Its reset circuit puts a fixed address into `rip`. On our kind of processor it lies 16 bytes below 4 GiB, at `0xFFFFFFF0`. The makers of your computer have put a chip with a program there. This program wakes up the memory and the disk, and then loads Windows. From this moment on the three steps never stop.

---

## Part 4: The code of this lesson

You can build a processor in a program. This one has a single register, called *box*, and it knows three instructions: 0 is *stop*, 1 is *load* and 2 is *plus*. Every instruction has two bytes: what to do, and a number.

**`WEEK011/tiny.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

STOP                          equ 0                             ; instruction: stop
LOAD                          equ 1                             ; order: load the box
PLUS                          equ 2                             ; order: add to the box

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Program:
  db        LOAD, 5                                             ; put 5 into the box
  db        PLUS, 3                                             ; add 3
  db        PLUS, 34                                            ; add 34
  db        STOP, 0                                             ; stop
Text:
  db        "place %d  instruction %d  box %d", 10, 0           ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fetches, decodes and executes until the instruction STOP.
;
; @details rbx is the place in the program, r12d is the only box, r13d is the instruction.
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
  xor       ebx, ebx                                            ; begin at place 0
  xor       r12d, r12d                                          ; the box holds 0
.main_Fetch:
  lea       rax, [Program]                                      ; load address of the program
  movzx     r13d, byte [rax+rbx]                                ; fetch the instruction
  movzx     ecx, byte [rax+rbx+1]                               ; fetch its number
.main_Decode:
  cmp       r13d, STOP                                          ; is it STOP?
  je        .main_Pop_Registers                                 ; branch if it is
  cmp       r13d, LOAD                                          ; is it LOAD?
  je        .main_Load                                          ; branch if it is
.main_Plus:
  add       r12d, ecx                                           ; execute PLUS
  jmp       .main_Show                                          ; go on
.main_Load:
  mov       r12d, ecx                                           ; execute LOAD
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the place
  mov       r8d, r13d                                           ; load the instruction
  mov       r9d, r12d                                           ; load the box
  call      printf                                              ; show them
  add       ebx, 2                                              ; go to the next instruction
  jmp       .main_Fetch                                         ; repeat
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
> - `push`: puts a number on the stack (chapter 24)
> - `sub`: subtracts (chapter 15)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `lea`: calculates an address (chapter 19)
> - `movzx`: copies a small number into a larger register (chapter 13)
> - `cmp`: compares two numbers (chapter 22)
> - `je`: jumps if both were equal (chapter 22)
> - `add`: adds (chapter 15)
> - `jmp`: goes on at another place (chapter 22)
> - `mov`: copies a number (chapter 12)
> - `call`: goes to a function (chapter 25)
> - `pop`: takes a number from the stack (chapter 24)
> - `ret`: goes back from a function (chapter 12)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 tiny.asm
PS> gcc tiny.obj -o tiny.exe
PS> .\tiny.exe
place 0  instruction 1  box 5
place 2  instruction 2  box 8
place 4  instruction 2  box 42
```

Compare the labels with this chapter: `.main_Fetch`, `.main_Decode`, `.main_Plus`, `.main_Load`. The register `ebx` plays the role of `rip`. The bytes behind `Program` are a program for your tiny processor. You have invented a machine language.

> **Try it**
>
> Write another program for the tiny processor, so that the box holds 100 at the end. Use *load* once and *plus* three times.
>
> Then something harder: add an instruction 3 with the name `LESS`, which subtracts its number. You need one more `cmp`, one more `je`, and a new part with a `sub`.

---

## Part 5: Common mistakes

- **“The processor knows what is code and what is data.”** It doesn’t. If `rip` points into a picture, it tries to run the picture.
- **“`cmp` changes the numbers.”** It only changes the flags.
- **“An instruction always takes one beat of the clock.”** Some take many, and sometimes several are done in one beat. That is the next chapter.

See every line of the programs of this chapter at work in [WEEK011a.md](WEEK011a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Who does it?

Write the part of the processor behind each job: registers, ALU, `rip`, flags, control unit.

| **Job**                                   | **Part** |
| ----------------------------------------- | -------- |
| knows the address of the next instruction |          |
| adds two numbers                          |          |
| remembers that the last result was zero   |          |
| looks at the bytes and turns on wires     |          |
| hold the numbers that you work with       |          |

### 2. Be the processor

These bytes lie at `0x2000`: `B8 0A 00 00 00 83 C0 05 83 C0 05 C3`. `rip` is `0x2000`. Fetch, decode and execute until you reach `ret`.

| **Step** | **rip before** | **Bytes** | **Instruction** | **eax after** |
| -------- | -------------- | --------- | --------------- | ------------- |
| 1        | `0x2000`       |           |                 |               |
| 2        |                |           |                 |               |
| 3        |                |           |                 |               |
| 4        |                |           |                 |               |

### 3. Be the tiny processor

Which number does the box hold at the end? How many lines does the program show?

```nasm
Program:
  db        LOAD, 10
  db        PLUS, 10
  db        LOAD, 3
  db        PLUS, 4
  db        STOP, 0
```

### 4. A jump back

In the second exercise somebody replaces the `ret` with a jump to `0x2005`. What does the processor do now? What happens to `eax`? When does it end?

### 5. For the game

Now you need your instruction `LESS` from the practice above. A player begins with 100 health, is hit for 35, finds medicine for 20 and is hit for 35 again. Write this story in the language of your tiny processor. Which number should the box show at the end?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. What are the three steps of the processor?
2. What does `rip` hold?
3. `rip` is `0x2000`, and the instruction there has three bytes. What does `rip` hold after it, if it is no jump?
4. What does a jump really change?
5. Which register number do the last three bits of `B9` name, and which register is that?
6. Which register must you not use as a free box?
7. *Chapter 8:* How does the number 5 lie in memory as a dword?
8. *Chapter 7:* What happens in the registers when the clock goes up?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK011`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK011
```

| Program | What it does |
| --- | --- |
| [less.asm](less.asm) | Solution: the tiny processor learns the instruction LESS. *(solution of an exercise)* |
| [tiny.asm](tiny.asm) | A tiny processor that runs its own language of numbers. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 less.asm
PS> gcc less.obj -o less.exe
PS> .\less.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK011a.md](WEEK011a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [09-processor.pdf](../textbook/steps/09-processor.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A jump is nothing but a new number in `rip`.
2. There are sixteen general registers with 64 bits.
3. `rsp` points to the top of the stack.
4. The flags remember facts about the last result.

---

## Glossary

|                                |                                                        |
| ------------------------------ | ------------------------------------------------------ |
| **fetch**                      | Reading the bytes of an instruction from memory.       |
| **decode**                     | Finding out what the bytes mean.                       |
| **execute**                    | Doing it.                                              |
| **instruction pointer, `rip`** | The register with the address of the next instruction. |
| **flags**                      | Single bits about the last result.                     |
| **jump**                       | An instruction that writes a new address into `rip`.   |

---

## Additional Resources

- [Slides of this week](WEEK011-SLIDES.pdf)
- [Every step in GDB](WEEK011a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/09-processor.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 10](../WEEK010/WEEK010.md) | [All weeks](../README.md#syllabus) | [Week 12](../WEEK012/WEEK012.md)
