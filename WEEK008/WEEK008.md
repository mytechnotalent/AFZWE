# Week 8: Registers and the Clock: How a Loop of Gates Remembers a Bit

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

- Explain how two gates can hold a bit
- Explain what the clock of a processor does
- Say what a register is made of

This week belongs to **Chapter 7: A machine that remembers** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 7

Last week was about *The Adder: How Gates Calculate and What a Carry Is*. You should be able to explain these sentences in your own words:

- A half adder adds two bits, a full adder adds two bits and a carry
- Eight full adders in a row add two bytes
- A result that is too large loses its highest bit, and the carry tells you
- Subtracting is adding the negative number
- The ALU is the part of the processor that calculates

---

All circuits until now forget. Change an input, and a moment later the output has changed too. Nothing stays. But a processor must keep numbers: the score, the health of the player, the place in the program. How can gates remember something?

---

## Part 1: The loop

Take two NOT gates and connect them in a circle. The output of each one is the input of the other one:

![Figure](img/WEEK008-FIG01.svg)

*The same loop in its two possible states.*

Look at the left picture. The upper gate gives 1. This 1 goes to the lower gate, which makes a 0 of it. The 0 goes back to the upper gate, which makes a 1 of it. And that is what we began with. So nothing changes. The loop holds itself.

The right picture is just as calm, with 0 and 1 swapped. The circuit has **two** states in which it can rest. It is a bit that stays.

It is not magic, and it is not forever. The gates need electricity to hold their outputs. Turn the power off, and the bit is gone. That is why you must save a game before you turn off the computer.

---

## Part 2: Writing into the loop

The loop has no input, so we can’t change it. Let us use NAND gates instead, because they have a second input:

![Figure](img/WEEK008-FIG02.svg)

*Two NAND gates that hold a bit. It is called an SR latch.*

Remember: a NAND with one input at 1 acts like a NOT for the other input. And a NAND with one input at 0 always gives 1.

| **set** | **reset** | **What happens**                                             |
| ------- | --------- | ------------------------------------------------------------ |
| 1       | 1         | Both gates act like NOT. The loop holds its bit.             |
| 0       | 1         | The upper gate must give 1. The bit becomes 1.               |
| 1       | 0         | The lower gate must give 1, so the upper one gives 0. The bit becomes 0. |
| 0       | 0         | Both would give 1. That makes no sense, and nobody may do it. |

A short 0 at *set* is enough. Afterwards both inputs are 1 again, and the loop keeps the new bit. Such a circuit is called a latch.

---

## Part 3: One wire for the bit, one wire to write

Set and reset are unpractical. We want one wire with the bit, *data*, and one that says when to store it, *write*. Two more NAND gates and a NOT do that:

![Figure](img/WEEK008-FIG03.svg)

*A D latch. It copies data while write is 1.*

- *write* = 0: both new gates give 1. The latch holds its bit, and *data* can do what it likes.
- *write* = 1: exactly one of the gates gives 0, the upper one if *data* is 1, the lower one if *data* is 0. The bit becomes the same as *data*.

This is called a D latch, with D for *data*. **It is one bit of memory, built from switches, and you know every part of it.**

> **Stop and predict**
>
> The four steps happen one after the other. Which bit is kept after each step?
>
> | **data** | **write** | **kept bit** |
> | -------- | --------- | ------------ |
> | 1        | 1         |              |
> | 0        | 0         |              |
> | 0        | 1         |              |
> | 1        | 0         |              |

The answers are 1, 1, 0 and 0. In the second and in the fourth step *write* is 0, so nothing changes. The program at the end of this chapter shows the same.

---

## Part 4: The clock

There is one problem left. While *write* is 1, the latch is open, and each change goes straight through. Think of a counter: a latch gives its number to an adder, the adder adds 1, and the result goes back into the latch. If the latch is open, the new number runs around again, and again. How often? As often as it can. That is chaos.

We need a door that lets a number through exactly once. The solution is two latches in a row that are never open together, like the two doors of an airlock:

![Figure](img/WEEK008-FIG04.svg)

*A flip-flop. While latch 1 is open, latch 2 is closed.*

When the clock is 0, the first latch is open and takes the new bit. The second one is closed and still shows the old one. When the clock changes to 1, the first one closes, and the second one opens and shows the bit. Nothing can run through both.

This is a flip-flop. It takes over a new bit at one moment only: **when the clock goes from 0 to 1**. At all other times it holds what it has.

> **Look deeper**
>
> In the drawing the NOT stands below the first latch. It turns the clock around for that latch, so one of the two is always closed.

The clock is a wire that changes between 0 and 1 all the time, very evenly. It comes from a small crystal that swings when electricity is connected to it, and a circuit makes the beat faster. Every flip-flop in the processor listens to it.

![Figure](img/WEEK008-FIG05.svg)

*The output changes only at the red lines, where the clock goes up.*

Now you can see what the speed of a processor means. “4 GHz” says that the clock goes up four billion times in a second. Between two beats lie 0.25 billionths of a second. In this time a number must leave its flip-flops, run through all gates of the ALU, and arrive at the next flip-flops. Remember the delay of a gate from chapter 5: only a few dozen gates fit between two beats. If a beat comes too early, a wrong number is stored.

In that time light travels only 7.5 centimeters. A computer that wants to be fast must be small.

---

## Part 5: A register

Put 64 flip-flops next to each other and connect them to the same clock. Each one holds one bit, all of them together hold a number with 64 bits. **This is a register.** It is no longer a picture of a box. You know what it is: 64 loops of gates.

![Figure](img/WEEK008-FIG06.svg)

*Eight flip-flops hold the byte 42. A register of our processor has 64 of them.*

A processor has a whole block of registers. To choose one, each has a number, and the block has multiplexers at its output, as you saw in chapter 5. An instruction like `mov eax, ecx` has two such numbers in its bytes: number 1 is the register to read, and number 0 is the register to write. For the register to write, one single *write* wire is turned on. All others stay off, so they keep their numbers.

That is why a `mov` copies. Reading a register only connects wires to its output. Nothing is taken out.

> **Look deeper**
>
> Fast memory inside a processor is built from the same loop in its smallest form: two NOT gates and two transistors as doors, together six transistors for each bit. It is called SRAM. You will meet it in chapter 10 as the *cache*.

---

## Part 6: The code of this lesson

The program builds a D latch from the function `Nand`. It keeps one bit in the loop between `r13d` and `r14d`.

**`WEEK008/latch.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

STEPS                         equ 4                             ; number of steps

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Inputs:
  db        1, 1                                                ; data 1, write on
  db        0, 0                                                ; data 0, write off
  db        0, 1                                                ; data 0, write on
  db        1, 0                                                ; data 1, write off
Text:
  db        "data %d  write %d  kept %d", 10, 0                 ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Works like a NAND gate.
;
; @details The result is 0 only if both inputs are 1.
;
; @param   eax  first bit
; @param   ecx  second bit
; @retval  eax  result
;
Nand:
.Nand_Start:
  and       eax, ecx                                            ; 1 only if both are 1
  xor       eax, 1                                              ; turn it around
  ret                                                           ; return to caller

;
; @brief   Writes to a bit and reads it back.
;
; @details r13d is the kept bit, r14d is its opposite. Each of them holds the other one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Inputs]                                       ; load address of the inputs
  mov       r12d, STEPS                                         ; load the number of steps
  xor       r13d, r13d                                          ; the kept bit is 0
  mov       r14d, 1                                             ; its opposite is 1
.main_Set:
  movzx     eax, byte [rbx]                                     ; load data
  movzx     ecx, byte [rbx+1]                                   ; load write
  call      Nand                                                ; 0 only if a 1 must be written
  mov       r15d, eax                                           ; keep it
  movzx     eax, byte [rbx]                                     ; load data
  xor       eax, 1                                              ; turn it around
  call      Nand                                                ; 0 only if a 0 must be written
  mov       edx, eax                                            ; keep it
.main_Loop:
  mov       eax, r15d                                           ; load the signal for 1
  mov       ecx, r14d                                           ; load the opposite bit
  call      Nand                                                ; first gate of the loop
  mov       r13d, eax                                           ; it is the kept bit
  mov       ecx, edx                                            ; load the signal for 0
  call      Nand                                                ; second gate of the loop
  mov       r14d, eax                                           ; it is the opposite bit
  mov       eax, r15d                                           ; load the signal for 1
  mov       ecx, r14d                                           ; load the new opposite bit
  call      Nand                                                ; the first gate sees the change
  mov       r13d, eax                                           ; now the bit is calm
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  movzx     r8d, byte [rbx+1]                                   ; load write
  movzx     edx, byte [rbx]                                     ; load data
  mov       r9d, r13d                                           ; load the kept bit
  call      printf                                              ; show them
  add       rbx, 2                                              ; go to the next step
  dec       r12d                                                ; count down
  jnz       .main_Set                                           ; repeat for all steps
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `and`: keeps some bits and clears the others (chapter 21)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `ret`: goes back from a function (chapter 12)
> - `push`: puts a number on the stack (chapter 24)
> - `sub`: subtracts (chapter 15)
> - `lea`: calculates an address (chapter 19)
> - `mov`: copies a number (chapter 12)
> - `movzx`: copies a small number into a larger register (chapter 13)
> - `call`: goes to a function (chapter 25)
> - `add`: adds (chapter 15)
> - `dec`: subtracts 1 (chapter 15)
> - `jnz`: jumps if they were different (chapter 22)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 latch.asm
PS> gcc latch.obj -o latch.exe
PS> .\latch.exe
data 1  write 1  kept 1
data 0  write 0  kept 1
data 0  write 1  kept 0
data 1  write 0  kept 0
```

Look at `.main_Loop`. The first gate needs the result of the second one, and the second one needs the result of the first one. In a circuit both work at the same time until they are calm. A program must do one after the other, so it calculates the first gate twice.

> **Try it**
>
> The rows behind `Inputs` are the steps, first data, then write. Write six steps of your own, change `STEPS` to 6, and predict the kept bits.

---

## Part 7: Common mistakes

- **“The electricity stays in the loop.”** No. New electricity flows from the power supply all the time. What stays is the *pattern* of on and off.
- **“A faster clock makes the gates faster.”** No. The gates take as long as they take. A faster clock only gives them less time.

See every line of the programs of this chapter at work in [WEEK008a.md](WEEK008a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Be a latch

The SR latch holds a 0 at the beginning. Which bit does it hold after each step?

| **set** | **reset** | **kept bit** |
| ------- | --------- | ------------ |
| 0       | 1         |              |
| 1       | 1         |              |
| 1       | 0         |              |
| 1       | 1         |              |

### 2. Be a flip-flop

A flip-flop takes over *data* only at the moment when the clock goes from 0 to 1. At the beginning its output is 0. Fill in the last row.

|            |     |     |     |     |     |     |     |
| ---------- | --- | --- | --- | --- | --- | --- | --- |
| **clock**  | 0   | 1   | 1   | 0   | 1   | 0   | 1   |
| **data**   | 1   | 1   | 0   | 0   | 0   | 1   | 1   |
| **output** | 0   |     |     |     |     |     |     |

### 3. Between two beats

| **Clock** | **Beats in one second** | **Time between two beats** |
| --------- | ----------------------- | -------------------------- |
| 1 GHz     |                         |                            |
| 2 GHz     |                         |                            |
| 4 GHz     |                         |                            |

A gate needs 0.01 nanoseconds. How many gates can stand in a row at most, if the clock has 4 GHz?

### 4. Count the parts

A D latch has four NAND gates and one NOT. A NAND has four transistors, and a NOT has two. A flip-flop has two D latches and one more NOT. How many transistors does a flip-flop have? And a register with 64 bits?

### 5. For the game

A game counts its pictures with a tiny register of three flip-flops. An adder adds 1 at every beat. It starts at 0. Which number does it hold after 5 beats, and which one after 10? Why?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. Why does a loop of two NOT gates have two calm states?
2. What happens to the kept bit of a D latch while *write* is 0?
3. At which moment does a flip-flop take over a new bit?
4. How many flip-flops does a register with 64 bits have?
5. Why is reading a register not the same as taking something out of it?
6. *Chapter 6:* Which circuit counts to three?
7. *Chapter 5:* What does a NAND give if one input is 0?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK008`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK008
```

| Program | What it does |
| --- | --- |
| [latch.asm](latch.asm) | One bit of memory, built from NAND gates. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 latch.asm
PS> gcc latch.obj -o latch.exe
PS> .\latch.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK008a.md](WEEK008a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [07-remember.pdf](../textbook/steps/07-remember.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Two gates in a loop can hold one bit.
2. A write wire decides when the bit may change.
3. The clock tells all parts when to take the next value.
4. A register is a row of such bits with one clock.
5. When the power is gone, the bits are gone.

---

## Glossary

|               |                                                              |
| ------------- | ------------------------------------------------------------ |
| **latch**     | A loop of gates that holds one bit.                          |
| **flip-flop** | Two latches that take over a bit exactly when the clock goes up. |
| **clock**     | The even beat that says when all flip-flops take over new bits. |
| **register**  | A group of flip-flops in the processor that holds one number. |

---

## Additional Resources

- [Slides of this week](WEEK008-SLIDES.pdf)
- [Every step in GDB](WEEK008a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/07-remember.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 7](../WEEK007/WEEK007.md) | [All weeks](../README.md#syllabus) | [Week 9](../WEEK009/WEEK009.md)
