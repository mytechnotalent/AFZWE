# Week 5: Gates: Building NOT and NAND from Transistors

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

By the end of this week and the next one, you will be able to:

- Build a NOT and a NAND gate from transistors
- Read the table of a gate
- Build AND, OR and XOR from nothing but NAND
- Explain how a circuit chooses between two inputs

This week belongs to **Chapter 5: Gates: switches that decide** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 4

Last week was about *Hex: Binary for People and Reading a Memory Dump*. You should be able to explain these sentences in your own words:

- One hex digit is exactly four bits
- Two hex digits are exactly one byte
- The digits A to F are worth 10 to 15
- 0x in front says that a number is hex
- Dumps are written in hex because every byte then has the same width

---

One switch alone can’t decide anything. But when switches work other switches, something new appears: a circuit that answers a question. “Are both of these on?” “Is at least one of them on?” Such a circuit is called a gate. The whole processor is built from gates, and from nothing else.

---

## Part 1: Two kinds of transistors

In chapter 2 you met a transistor that is on when its gate is high. It is called NMOS. There is also the opposite kind, PMOS, which is on when its gate is low.

| **Voltage at the gate** | **NMOS** | **PMOS** |
| ----------------------- | -------- | -------- |
| low (0)                 | off      | **on**   |
| high (1)                | **on**   | off      |

> **Watch out**
>
> The word *gate* has two meanings. The gate of a transistor is one of its three connections. A logic gate is a circuit made of several transistors. Both names are old, and we have to live with them.

---

## Part 2: NOT: the smallest gate

Take one of each kind. Put the PMOS at the top, between the output and 1 volt. Put the NMOS at the bottom, between the output and 0 volts. Connect both gates to the same input.

![Figure](img/WEEK005-FIG01.svg)

*A NOT gate with both inputs. The green transistor is on.*

**Input 0:** the PMOS is on and connects the output to 1 volt. The NMOS is off. The output is 1.

**Input 1:** the PMOS is off. The NMOS is on and connects the output to 0 volts. The output is 0.

The output is always the opposite of the input. That is why it is called NOT.

Notice something important. One of the two is always off. So there is never an open way from 1 volt straight to 0 volts. When nothing changes, almost no current flows, and almost no heat is made. This way of building is called *CMOS*, and it is the reason why a computer fits into your pocket.

---

## Part 3: NAND: a gate with two inputs

Now take four transistors. The two PMOS stand **side by side**, so one of them is enough to connect the output to 1 volt. The two NMOS stand **in a row**, so both must be on to connect the output to 0 volts.

![Figure](img/WEEK005-FIG02.svg)

*A NAND gate. Input a works the two transistors with an a, and input b the other two.*

> **Stop and predict**
>
> Go through all four cases. Which transistors are on? Is the output connected to 1 volt or to 0 volts?
>
> | **a** | **b** | **output** |
> | ----- | ----- | ---------- |
> | 0     | 0     |            |
> | 0     | 1     |            |
> | 1     | 0     |            |
> | 1     | 1     |            |

If a or b is 0, at least one PMOS is on, and the output is 1. Only if both are 1, both NMOS are on, and the output is 0:

![Figure](img/WEEK005-FIG03.svg)

A table with all inputs and their outputs is called a truth table. With two inputs it has four rows, with three it has eight. A gate has no secrets beyond its table.

The name is short for *not and*. It is the opposite of AND, which gives 1 only if both inputs are 1.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK005`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK005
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

Go to [WEEK005a.md](WEEK005a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [05-gates.pdf](../textbook/steps/05-gates.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A gate is a small circuit that decides.
2. NOT turns a bit around.
3. NAND is 0 only if both inputs are 1.
4. A truth table lists every possible input.

---

## Additional Resources

- [Slides of this week](WEEK005-SLIDES.pdf)
- [Every step in GDB](WEEK005a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/05-gates.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 4](../WEEK004/WEEK004.md) | [All weeks](../README.md#syllabus) | [Week 6](../WEEK006/WEEK006.md)
