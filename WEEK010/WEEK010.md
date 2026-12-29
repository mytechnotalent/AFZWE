# Week 10: The Processor: Parts, Instructions and the Three Steps Fetch, Decode, Execute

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

- Name the parts of a processor and say what each one does
- Follow three real instructions byte by byte
- Name the sixteen registers
- Explain what `rip`, `rsp` and the flags are for

This week belongs to **Chapter 9: The processor, step by step** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 9

Last week was about *Memory: Addresses, Bytes and Little-Endian Order*. You should be able to explain these sentences in your own words:

- Main memory keeps each bit as a tiny charge that must be refreshed
- Every byte has its own address
- The lowest byte of a number stands first, and this is called little-endian
- Memory does not know what its bytes mean
- The instruction decides how the bytes are read

---

You have switches, gates, an adder, registers and memory. Now we connect them. What comes out is a machine that follows orders, and those orders are the program that you write.

---

## Part 1: The parts

![Figure](img/WEEK010-FIG01.svg)

*A simple processor. Red wires say what to do, the others carry numbers.*

|                  |                                                              |
| ---------------- | ------------------------------------------------------------ |
| **registers**    | Sixteen numbers with 64 bits each, right where the work is done. |
| **ALU**          | Calculates. You built it in chapter 6.                       |
| **`rip`**        | One more register. It holds the address of the next instruction. Its name is short for *instruction pointer*. |
| **flags**        | Single bits that say something about the last result, for example “it was zero”. |
| **control unit** | Looks at the bytes of an instruction and turns on the right wires. |

---

## Part 2: Instructions are numbers too

A program lies in memory, just like letters and pictures. Here is a very small one, with the bytes that NASM makes for it:

| **Address** | **Bytes**        | **You wrote** | **Meaning**      |
| ----------- | ---------------- | ------------- | ---------------- |
| `0x1000`    | `B8 05 00 00 00` | `mov eax, 5`  | put 5 into `eax` |
| `0x1005`    | `83 C0 03`       | `add eax, 3`  | add 3 to `eax`   |
| `0x1008`    | `C3`             | `ret`         | go back          |

The instructions have different lengths: five bytes, three bytes, one byte. The longest possible one has fifteen. The processor finds out how long an instruction is while it reads it.

And please notice what is **not** there. Nothing in memory says “here is an instruction”. The processor treats the bytes at `rip` as an instruction because `rip` points at them. That is the only reason.

---

## Part 3: The three steps

For every instruction the processor does the same three things:

1. Fetch: read the bytes at the address in `rip`.
2. Decode: find out what they mean, and set `rip` to the address behind them.
3. Execute: do it.

Then it starts again. It does nothing else, from the moment you turn on the computer until you turn it off. Let us follow our program, step by step and bit by bit.

### First instruction: B8 05 00 00 00

**Fetch.** `rip` holds `0x1000`. This number goes out on the address wires. Memory answers with the bytes that begin there: `B8 05 00 00 00 83 C0 03` and more.

**Decode.** The first byte is `B8`. In bits it is `10111 000`. The front part, `10111`, means *put a number with four bytes into a register*. The last three bits say which register. `000` is register number 0, and that is `eax`. So four more bytes belong to this instruction, `05 00 00 00`, and with the lowest byte first that is 5. Together these are five bytes, so `rip` becomes `0x1005`.

**Execute.** The control unit puts the 5 on the wires that lead to the registers, and turns on the *write* wire of register 0. When the clock goes up, 32 flip-flops take over the new bits. Now `eax` holds 5.

### Second instruction: 83 C0 03

**Fetch.** `rip` holds `0x1005`. Memory answers with `83 C0 03 C3`.

**Decode.** `83` means *calculate with a register and a small number of one byte*. But which calculation, and which register? That is in the next byte:

![Figure](img/WEEK010-FIG02.svg)

*The byte `C0` in its three parts.*

The third byte is the number 3. Three bytes, so `rip` becomes `0x1008`.

**Execute.** Now all the parts from the last chapters work together:

- The multiplexer behind the registers gets the number 0. So `eax`, which is 5, goes to input a of the ALU.
- The 3 goes to input b.
- The multiplexer inside the ALU gets the number for *add*. So the result of the adder is let through: 8.
- The *write* wire of register 0 is turned on.
- The clock goes up. `eax` holds 8. At the same moment the flags store that the result was not zero and had no carry.

That was one `add`. There was never a place where the processor “thought”. Bits from your program turned on wires, and electricity did the rest.

> **Stop and predict**
>
> The three bits for *subtract* are `101`. Which three bytes does NASM make for `sub eax, 3`? Hint: only the middle part of the second byte changes.
>
> My answer: \_\_\_\_\_\_\_\_

The second byte becomes `11 101 000`, which is `1110 1000`, and that is `E8`. So the instruction is `83 E8 03`. You have just done the work of an assembler by hand.

### Third instruction: C3

`C3` is `ret`. It takes an address from a place in memory that is called the stack, and puts it into `rip`. So the next fetch happens at a completely different place, there where your program was called. More about it in chapter 11.

### The whole trace

| **Step** | **rip before** | **Bytes**        | **eax after** |
| -------- | -------------- | ---------------- | ------------- |
| 1        | `0x1000`       | `B8 05 00 00 00` | 5             |
| 2        | `0x1005`       | `83 C0 03`       | 8             |
| 3        | `0x1008`       | `C3`             | 8             |

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK010`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK010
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

Go to [WEEK010a.md](WEEK010a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [09-processor.pdf](../textbook/steps/09-processor.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Instructions are numbers in memory.
2. Fetch gets the bytes, decode finds out what they mean, execute does it.
3. `rip` holds the address of the next instruction.
4. The processor only ever does one small thing after another.

---

## Additional Resources

- [Slides of this week](WEEK010-SLIDES.pdf)
- [Every step in GDB](WEEK010a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/09-processor.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 9](../WEEK009/WEEK009.md) | [All weeks](../README.md#syllabus) | [Week 11](../WEEK011/WEEK011.md)
