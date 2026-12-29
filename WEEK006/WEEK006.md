# Week 6: Gates: Building Everything from NAND and Choosing with a Multiplexer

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

- Build a NOT and a NAND gate from transistors
- Read the table of a gate
- Build AND, OR and XOR from nothing but NAND
- Explain how a circuit chooses between two inputs

This week belongs to **Chapter 5: Gates: switches that decide** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 5

Last week was about *Gates: Building NOT and NAND from Transistors*. You should be able to explain these sentences in your own words:

- A gate is a small circuit that decides
- NOT turns a bit around
- NAND is 0 only if both inputs are 1
- A truth table lists every possible input

---

## Part 1: The gates you need

![Figure](img/WEEK006-FIG01.svg)

The small circle at the end of a symbol means *turned around*. AND with a circle is NAND.

XOR is short for *exclusive or*. “You can have cake or ice cream”, says your grandmother, and she means one of them, and not both. That is XOR. The OR of the computer also gives 1 if you take both.

---

## Part 2: Everything from NAND

Here is something surprising. You need only one kind of gate. All others can be made from NAND.

**NOT** is a NAND with both inputs connected. If a is 0, both are 0, and the output is 1. If a is 1, both are 1, and the output is 0.

**AND** is a NAND with a NOT behind it.

**OR** needs three. Turn both inputs around, then use NAND. Why? The NAND gives 0 only if both of its inputs are 1. They are both 1 only if a and b were both 0. So the output is 0 only if both were 0, and that is OR.

**XOR** needs four:

![Figure](img/WEEK006-FIG02.svg)

*XOR made of four NAND gates.*

Follow the wires for every case. This is the full trace:

|       |       |                    |                         |                         |                              |
| ----- | ----- | ------------------ | ----------------------- | ----------------------- | ---------------------------- |
| **a** | **b** | **gate 1**<br>a, b | **gate 2**<br>a, gate 1 | **gate 3**<br>b, gate 1 | **gate 4**<br>gate 2, gate 3 |
| 0     | 0     | 1                  | 1                       | 1                       | **0**                        |
| 0     | 1     | 1                  | 1                       | 0                       | **1**                        |
| 1     | 0     | 1                  | 0                       | 1                       | **1**                        |
| 1     | 1     | 0                  | 1                       | 1                       | **0**                        |

The last column is 1 exactly when a and b are different.

> **Look deeper**
>
> A real chip uses shortcuts and has other gates too, because fewer transistors are faster and need less space. But it would work with NAND alone. The computer that took people to the moon in 1969 was built from thousands of gates of one single kind, the NOR.

---

## Part 3: Choosing: the multiplexer

A processor must choose all the time: this number or that one? The circuit for it is called a multiplexer, or short mux. It has two inputs, a and b, and a third one, *choose*.

![Figure](img/WEEK006-FIG03.svg)

*A multiplexer for one bit.*

An AND gate is like a door. If one input is 0, the output is 0, no matter what comes at the other input: the door is closed. If it is 1, the other input goes through: the door is open. *choose* opens one door and closes the other one. The OR gate puts both ways together.

- *choose* = 0: the upper door is open, and the output is a.
- *choose* = 1: the lower door is open, and the output is b.

There is no “if” in the circuit. Both ways are always there, and electricity always flows through both. One of them is only made silent. Keep this picture. It will return when we talk about how a processor chooses its next instruction.

---

## Part 4: Gates need time

A gate is not finished at once. Its transistors must first charge the wire behind it. This is called the delay of the gate. In a modern chip it is about ten millionths of a millionth of a second. In our XOR a signal must go through three gates in a row, so it takes three delays.

During this time the output can be wrong. It may even jump back and forth. So nobody is allowed to look too early. Who says when it is time to look? That is the clock, and you will meet it in chapter 7.

---

## Part 5: The code of this lesson

The program has one small function with the name `Nand`. Everything else is built from it, as on the last pages.

**`WEEK006/gates.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Title:
  db        "a  b  nand and  or   xor", 10, 0                   ; names of the columns
Text_Inputs:
  db        "%d  %d  ", 0                                       ; the two inputs
Text_Bit:
  db        "%d    ", 0                                         ; one result
Text_End:
  db        10, 0                                               ; new line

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
; @brief   Shows one result.
;
; @details None
;
; @param   eax  bit
; @retval  None
;
Show:
.Show_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       edx, eax                                            ; load the bit
  lea       rcx, [Text_Bit]                                     ; load address of the text
  call      printf                                              ; show it
.Show_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Shows the results of four gates for all inputs.
;
; @details ebx is input a, r12d is input b, r13d is the result of the first gate.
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
  lea       rcx, [Text_Title]                                   ; load address of the names
  call      printf                                              ; show them
  xor       ebx, ebx                                            ; a is 0
  xor       r12d, r12d                                          ; b is 0
.main_Inputs:
  lea       rcx, [Text_Inputs]                                  ; load address of the text
  mov       edx, ebx                                            ; load a
  mov       r8d, r12d                                           ; load b
  call      printf                                              ; show both
.main_Nand:
  mov       eax, ebx                                            ; load a
  mov       ecx, r12d                                           ; load b
  call      Nand                                                ; one gate
  mov       r13d, eax                                           ; keep the result
  call      Show                                                ; show it
.main_And:
  mov       eax, r13d                                           ; load the result of NAND
  mov       ecx, r13d                                           ; load it again
  call      Nand                                                ; a second gate turns it around
  call      Show                                                ; show it
.main_Or:
  mov       eax, ebx                                            ; load a
  mov       ecx, ebx                                            ; load a again
  call      Nand                                                ; turn a around
  mov       edx, eax                                            ; keep it
  mov       eax, r12d                                           ; load b
  mov       ecx, r12d                                           ; load b again
  call      Nand                                                ; turn b around
  mov       ecx, edx                                            ; load the turned a
  call      Nand                                                ; the third gate makes OR
  call      Show                                                ; show it
.main_Xor:
  mov       eax, ebx                                            ; load a
  mov       ecx, r13d                                           ; load the result of NAND
  call      Nand                                                ; second gate
  mov       edx, eax                                            ; keep it
  mov       eax, r12d                                           ; load b
  mov       ecx, r13d                                           ; load the result of NAND
  call      Nand                                                ; third gate
  mov       ecx, edx                                            ; load the second result
  call      Nand                                                ; the fourth gate makes XOR
  call      Show                                                ; show it
.main_Next:
  lea       rcx, [Text_End]                                     ; load address of the new line
  call      printf                                              ; show it
  xor       r12d, 1                                             ; change b
  jnz       .main_Inputs                                        ; repeat if b is 1 now
  xor       ebx, 1                                              ; change a
  jnz       .main_Inputs                                        ; repeat if a is 1 now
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
> - `and`: keeps some bits and clears the others (chapter 21)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `ret`: goes back from a function (chapter 12)
> - `sub`: subtracts (chapter 15)
> - `mov`: copies a number (chapter 12)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `add`: adds (chapter 15)
> - `push`: puts a number on the stack (chapter 24)
> - `jnz`: jumps if they were different (chapter 22)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 gates.asm
PS> gcc gates.obj -o gates.exe
PS> .\gates.exe
a  b  nand and  or   xor
0  0  1    0    0    0    
0  1  1    0    1    1    
1  0  1    0    1    1    
1  1  0    1    1    0    
```

Compare the output with the truth tables. They are the same. The part `.main_Xor` calls `Nand` three times, because the first of the four gates was calculated already.

Real instructions have these names too. `and`, `or`, `xor` and `not` do the same with 32 or 64 bits at once: one gate for each bit, all at the same time.

> **Try it**
>
> Draw a circuit from NAND gates that gives 1 only if both inputs are 0. Its name is NOR. How many gates do you need? The answer is at the end of the book.

---

## Part 6: Common mistakes

- **“OR and XOR are the same.”** They differ in one row: if both inputs are 1.
- **“A gate waits for its inputs.”** It doesn’t. It always shows a result for what is there at the moment, even if it is nonsense.

See every line of the programs of this chapter at work in [WEEK006a.md](WEEK006a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Which gate is it?

Each of the last four columns belongs to another gate. Find their names.

| **a** | **b**    | **gate 1** | **gate 2** | **gate 3** | **gate 4** |
| ----- | -------- | ---------- | ---------- | ---------- | ---------- |
| 0     | 0        | 0          | 1          | 0          | 0          |
| 0     | 1        | 1          | 1          | 0          | 1          |
| 1     | 0        | 1          | 1          | 0          | 1          |
| 1     | 1        | 0          | 0          | 1          | 1          |
|       | **name** |            |            |            |            |

### 2. Trace a circuit

The first gate is a NAND with a at both inputs. The second gate is a NAND with the result of the first one and b.

| **a** | **b** | **first gate** | **second gate** |
| ----- | ----- | -------------- | --------------- |
| 0     | 0     |                |                 |
| 0     | 1     |                |                 |
| 1     | 0     |                |                 |
| 1     | 1     |                |                 |

### 3. Two doors

A multiplexer has a = 1 and b = 0. What is the output for *choose* = 0, and what is it for *choose* = 1? Which of its two AND gates is closed each time?

### 4. Three inputs

You have only gates with two inputs. Build a circuit that gives 1 only if a, b **and** c are 1. How many AND gates do you need? And how many NAND gates, if you have nothing else?

### 5. For the game

A door opens if the player has the key and stands in front of it. It also opens if somebody has pulled the lever. Draw it with one AND and one OR. Then fill in the table.

| **key** | **in front** | **lever** | **open?** |
| ------- | ------------ | --------- | --------- |
| 1       | 0            | 0         |           |
| 1       | 1            | 0         |           |
| 0       | 0            | 1         |           |
| 0       | 1            | 0         |           |

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. Which transistors are on in a NAND gate, if a is 1 and b is 0?
2. Write the truth table of AND.
3. How do you make a NOT from a NAND?
4. Why does a CMOS gate need almost no energy when nothing changes?
5. What does a multiplexer do?
6. *Chapter 4:* What is `1010` in hex?
7. *Chapter 3:* How many rows does a truth table with four inputs have?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK006`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK006
```

| Program | What it does |
| --- | --- |
| [gates.asm](gates.asm) | Builds AND, OR and XOR from nothing but NAND gates. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 gates.asm
PS> gcc gates.obj -o gates.exe
PS> .\gates.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK006a.md](WEEK006a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [05-gates.pdf](../textbook/steps/05-gates.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. AND, OR and XOR can all be built from NAND.
2. XOR is 1 if the inputs are different.
3. A multiplexer lets one bit choose between two others.
4. Every gate needs a little time, and a long chain needs more.

---

## Glossary

|                             |                                                              |
| --------------------------- | ------------------------------------------------------------ |
| **gate**                    | A circuit of transistors that makes one bit from other bits. |
| **truth table**             | A list of all inputs and their outputs.                      |
| **NOT, AND, OR, XOR, NAND** | Turned around; both; at least one; different; not both.      |
| **multiplexer**             | A circuit that lets one of several inputs through.           |
| **delay**                   | The time until the output of a gate is right.                |

---

## Additional Resources

- [Slides of this week](WEEK006-SLIDES.pdf)
- [Every step in GDB](WEEK006a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/05-gates.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 5](../WEEK005/WEEK005.md) | [All weeks](../README.md#syllabus) | [Week 7](../WEEK007/WEEK007.md)
