# Week 7: The Adder: How Gates Calculate and What a Carry Is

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

- Add two binary numbers on paper
- Build a circuit that adds
- Explain what a carry is, and what happens when a number gets too large
- Say what the ALU of a processor does

This week belongs to **Chapter 6: A machine that adds** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 6

Last week was about *Gates: Building Everything from NAND and Choosing with a Multiplexer*. You should be able to explain these sentences in your own words:

- AND, OR and XOR can all be built from NAND
- XOR is 1 if the inputs are different
- A multiplexer lets one bit choose between two others
- Every gate needs a little time, and a long chain needs more

---

A gate knows nothing about numbers. It has two wires at one side and one at the other. In this chapter we put a few gates together, and suddenly they can add. There is no trick. You will be able to follow every single bit.

---

## Part 1: Adding on paper

You learned to add from right to left. When a column is more than 9, you write the last digit and carry a 1 to the next column. In binary it is the same, only that a column is full much earlier:

| **bits**  | **sum** | **you write** |
| --------- | ------- | ------------- |
| 0 + 0     | 0       | 0, carry 0    |
| 0 + 1     | 1       | 1, carry 0    |
| 1 + 0     | 1       | 1, carry 0    |
| 1 + 1     | 2       | 0, carry 1    |
| 1 + 1 + 1 | 3       | 1, carry 1    |

Here is 42 + 23. Go from right to left. In each column, add the three bits above the line:

|             |     |     |     |     |     |     |     |     |
| ----------- | --- | --- | --- | --- | --- | --- | --- | --- |
| **carry**   | 0   | 1   | 1   | 1   | 1   | 1   | 0   | 0   |
| **42**      | 0   | 0   | 1   | 0   | 1   | 0   | 1   | 0   |
| **23**      | 0   | 0   | 0   | 1   | 0   | 1   | 1   | 1   |
| **sum: 65** | 0   | 1   | 0   | 0   | 0   | 0   | 0   | 1   |

The result `01000001` is 64 + 1 = 65. Look at the red row. A carry was born in the second column from the right and walked through five more.

---

## Part 2: The half adder

Look at the table for two bits again. Do you know the column *sum*? It is 0, 1, 1, 0: that is XOR. And the carry is 0, 0, 0, 1: that is AND. So two gates are enough to add two bits:

![Figure](img/WEEK007-FIG01.svg)

*A half adder: two gates that add two bits.*

This circuit is called a half adder.

---

## Part 3: The full adder

It is only half of what we need. From the second column on there are **three** bits, because a carry can come from the right. So we use two half adders. The first one adds a and b. The second one adds the carry to their sum. If one of them makes a carry, it goes to the next column:

![Figure](img/WEEK007-FIG02.svg)

*A full adder: two half adders and an OR gate.*

This is the full adder. It has five gates. Its complete table has eight rows:

| **a** | **b** | **carry in** | **carry out** | **sum** |
| ----- | ----- | ------------ | ------------- | ------- |
| 0     | 0     | 0            | 0             | 0       |
| 0     | 0     | 1            | 0             | 1       |
| 0     | 1     | 0            | 0             | 1       |
| 0     | 1     | 1            | 1             | 0       |
| 1     | 0     | 0            | 0             | 1       |
| 1     | 0     | 1            | 1             | 0       |
| 1     | 1     | 0            | 1             | 0       |
| 1     | 1     | 1            | 1             | 1       |

Read the last two columns together as one binary number. They count how many of the inputs are 1: 00, 01, 10 or 11. A full adder is a circuit that counts to three.

---

## Part 4: Eight of them in a row

Put eight full adders next to each other. Connect the carry out of each one to the carry in of the next one. Now you have a machine that adds bytes:

![Figure](img/WEEK007-FIG03.svg)

*42 + 23 in eight full adders. The carries run from right to left along the red wires.*

There is no step “now add” in it. The numbers lie at the wires, and after a short time the sum lies at the other side, as water finds its way through pipes.

But the last adder is only right when the carry has come through all others before it. With 64 bits that would take long. Real processors therefore calculate carries for whole groups in advance. The result is exactly the same, only faster.

---

## Part 5: When the result does not fit

> **Stop and predict**
>
> Add 200 and 100 with eight full adders. The true sum is 300, but a byte only goes up to 255. What stands in the eight bits at the end?
>
> My answer: \_\_\_\_\_\_\_\_

|             |     |     |     |     |     |     |     |     |
| ----------- | --- | --- | --- | --- | --- | --- | --- | --- |
| **carry**   | 1   | 0   | 0   | 0   | 0   | 0   | 0   | 0   |
| **200**     | 1   | 1   | 0   | 0   | 1   | 0   | 0   | 0   |
| **100**     | 0   | 1   | 1   | 0   | 0   | 1   | 0   | 0   |
| **sum: 44** | 0   | 0   | 1   | 0   | 1   | 1   | 0   | 0   |

The result is 44. The last adder made a carry, but there is no ninth adder to take it. 300 needs the bits `1 0010 1100`, and the 1 at the front is lost. It was worth 256, and 300 − 256 = 44.

So numbers in a computer run in a circle, like the hand of a clock. After 255 comes 0 again. This is called overflow.

The carry is not completely lost. The processor keeps the last one in a special bit, the *carry flag*. Your program can look at it and find out that something went wrong. That is a topic of chapter 17.

> **Watch out**
>
> An overflow gives no message. The processor does not stop, and nothing turns red. The number is just wrong. In 1996 a rocket worth hundreds of millions of dollars was destroyed 40 seconds after its start, because a number was too large for its 16 bits.

---

## Part 6: Subtracting without a new machine

Do we need a second circuit to subtract? No, and the reason is the circle.

On a clock, going back 3 hours is the same as going forward 9 hours, because 12 is the full circle. In a byte the full circle is 256. So subtracting 23 is the same as adding 256 − 23 = 233.

How do we get 233 without subtracting? Turn all bits around and add 1:

| **Step**             | **Bits**   | **Number** |
| -------------------- | ---------- | ---------- |
| the number           | `00010111` | 23         |
| turn all bits around | `11101000` | 232        |
| add 1                | `11101001` | 233        |

It works because a number and its turned-around twin always add up to `11111111`, which is 255. One more makes 256, the full circle.

Now 42 − 23 becomes 42 + 233 = 275, and without the ninth bit it is 19. Correct!

![Figure](img/WEEK007-FIG04.svg)

*One circuit for adding and subtracting. The red wire turns b around and gives the 1 to add.*

XOR is a NOT that can be turned on. If the red wire is 0, b goes through unchanged. If it is 1, all bits of b turn around, and the same wire is the carry that adds 1. One wire makes a subtractor out of an adder. How the same idea gives us numbers below zero, you will see in chapter 16.

---

## Part 7: The ALU

A processor can do more than add. It has a circuit for each simple job: adding, AND, OR, XOR, moving bits to the side. All of them work **at the same time** on the same two numbers. A multiplexer at the end lets one result through, and the others are thrown away.

![Figure](img/WEEK007-FIG05.svg)

*The ALU. All circuits work, and one result is chosen.*

This part is called the ALU, the *arithmetic logic unit*. “Which one?” is answered by a few wires, and what is on these wires comes from your program. When you write `add` or `xor`, you choose an input of this multiplexer. That is really all.

---

## Part 8: The code of this lesson

The program adds like the wires: bit by bit, with two half adders and an OR. It never uses the instruction `add`.

**`WEEK007/adder.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

FIRST                         equ 42                            ; first number
SECOND                        equ 23                            ; second number
BEHIND_BYTE                   equ 256                           ; place behind the last bit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d + %d = %d", 10, 0                               ; line for the numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds two bytes with AND, OR and XOR.
;
; @details r13d collects the sum, r14d is the carry, r15d is the value of the place.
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
  mov       ebx, FIRST                                          ; load the first number
  mov       r12d, SECOND                                        ; load the second number
  xor       r13d, r13d                                          ; the sum is 0
  xor       r14d, r14d                                          ; no carry yet
  mov       r15d, 1                                             ; begin at the last place
.main_Half:
  mov       eax, ebx                                            ; copy the first number
  and       eax, 1                                              ; keep its last bit
  mov       ecx, r12d                                           ; copy the second number
  and       ecx, 1                                              ; keep its last bit
  mov       edx, eax                                            ; copy the first bit
  xor       edx, ecx                                            ; first XOR gate
  and       eax, ecx                                            ; first AND gate
.main_Full:
  mov       ecx, edx                                            ; copy the result of the XOR gate
  xor       edx, r14d                                           ; second XOR gate, the sum bit
  and       ecx, r14d                                           ; second AND gate
  or        eax, ecx                                            ; the OR gate makes the new carry
  mov       r14d, eax                                           ; keep it for the next place
  imul      edx, r15d                                           ; give the bit its value
  or        r13d, edx                                           ; put it into the sum
.main_Next:
  shr       ebx, 1                                              ; next bit of the first number
  shr       r12d, 1                                             ; next bit of the second number
  shl       r15d, 1                                             ; the next place is worth double
  cmp       r15d, BEHIND_BYTE                                   ; compare with the end
  jne       .main_Half                                          ; repeat for all eight bits
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, FIRST                                          ; load the first number
  mov       r8d, SECOND                                         ; load the second number
  mov       r9d, r13d                                           ; load the sum
  call      printf                                              ; show them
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
> - `push`: puts a number on the stack (chapter 24)
> - `sub`: subtracts (chapter 15)
> - `mov`: copies a number (chapter 12)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `and`: keeps some bits and clears the others (chapter 21)
> - `or`: turns bits on (chapter 21)
> - `imul`: multiplies, with a sign (chapter 20)
> - `shr`: moves all bits to the right (chapter 21)
> - `shl`: moves all bits to the left (chapter 21)
> - `cmp`: compares two numbers (chapter 22)
> - `jne`: jumps if they were different (chapter 22)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `add`: adds (chapter 15)
> - `pop`: takes a number from the stack (chapter 24)
> - `ret`: goes back from a function (chapter 12)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 adder.asm
PS> gcc adder.obj -o adder.exe
PS> .\adder.exe
42 + 23 = 65
```

`.main_Half` is the first half adder, and `.main_Full` is the second one with the OR gate. The program has one full adder and uses it eight times, one after the other. The real circuit has eight of them and uses them all together. That is the difference between a program and a machine.

> **Try it**
>
> Change the numbers to 200 and 100. The line shows 44. Then find two numbers whose sum is exactly 0, although neither of them is 0.

---

## Part 9: Common mistakes

- **Forgetting the carry of the last column.** It exists, even if it has no place in the result.
- **Reading 1 + 1 = 10 as “ten”.** It is two, written in binary.

See every line of the programs of this chapter at work in [WEEK007a.md](WEEK007a.md).

---

## Part 10: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Add on paper

Write the carries above the columns. Then check your results in decimal.

`00001101 + 00000111` \_\_\_\_\_\_\_\_

`00111111 + 00000001` \_\_\_\_\_\_\_\_

`10000000 + 10000000` \_\_\_\_\_\_\_\_

### 2. Be a full adder

| **a** | **b** | **carry in** | **carry out** | **sum** |
| ----- | ----- | ------------ | ------------- | ------- |
| 1     | 0     | 1            |               |         |
| 0     | 0     | 1            |               |         |
| 1     | 1     | 1            |               |         |
| 1     | 1     | 0            |               |         |

### 3. Around the circle

All numbers are bytes. What comes out?

| **Calculation** | **Result** |
| --------------- | ---------- |
| 255 + 2         |            |
| 250 + 20        |            |
| 0 − 5           |            |
| 100 − 101       |            |

### 4. Subtract by adding

Calculate 50 − 20 as the ALU does it. Write down the bits of 20, turn them around, add 1, and add the result to 50. What do you do with the last carry?

### 5. Count the gates

A full adder has five gates. How many does an adder for a byte have, and how many one for 64 bits? Through how many full adders does the carry run, if a byte adds 255 and 1?

### 6. For the game

A player has 3 shots left. The number is one byte. A weapon that fires four shots at once subtracts 4 without looking. How many shots does the player have now? What must the game do before it subtracts?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 11: Review

1. Add `00001111` and `00000001` on paper.
2. Which two gates make a half adder?
3. Why does a full adder need three inputs?
4. What is 250 + 10 in one byte?
5. How do you turn 5 into the number that you must add to subtract 5 in a byte?
6. What does the multiplexer in the ALU do?
7. *Chapter 5:* What does an AND gate do if one of its inputs is 0?
8. *Chapter 4:* Write 65 in hex.

---

## Part 12: The Programs of This Week

All programs of this chapter lie in the folder `WEEK007`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK007
```

| Program | What it does |
| --- | --- |
| [adder.asm](adder.asm) | Adds two numbers bit by bit, like the wires in the processor. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 adder.asm
PS> gcc adder.obj -o adder.exe
PS> .\adder.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK007a.md](WEEK007a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [06-adder.pdf](../textbook/steps/06-adder.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A half adder adds two bits, a full adder adds two bits and a carry.
2. Eight full adders in a row add two bytes.
3. A result that is too large loses its highest bit, and the carry tells you.
4. Subtracting is adding the negative number.
5. The ALU is the part of the processor that calculates.

---

## Glossary

|                |                                                              |
| -------------- | ------------------------------------------------------------ |
| **carry**      | The 1 that goes to the next column.                          |
| **half adder** | Two gates that add two bits.                                 |
| **full adder** | A circuit that adds two bits and a carry.                    |
| **overflow**   | A result does not fit into its bits and starts again from the other end. |
| **ALU**        | The part of the processor that calculates.                   |

---

## Additional Resources

- [Slides of this week](WEEK007-SLIDES.pdf)
- [Every step in GDB](WEEK007a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/06-adder.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 6](../WEEK006/WEEK006.md) | [All weeks](../README.md#syllabus) | [Week 8](../WEEK008/WEEK008.md)
