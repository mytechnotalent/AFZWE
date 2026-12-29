# Week 26: Multiplying: imul, mul and Results in Two Registers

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

- Multiply with `imul`
- Divide with `div` and use what is left over
- Explain why `edx` must be prepared
- Say why a division by zero ends your program

This week belongs to **Chapter 20: Multiplying and dividing** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 25

Last week was about *Reading and Writing Memory: Sizes, Alignment and Choosing a Place*. You should be able to explain these sentences in your own words:

- dword means four bytes, qword means eight
- No `mov` can copy from memory to memory
- An even address is faster than a crooked one
- Registers are for now, memory is for later

---

Multiplying and dividing are a little different from adding. The results can be much larger, or there can be two of them. So these instructions have special rules, and special rules cause special mistakes.

---

## Part 1: On paper first

Let us multiply 13 by 11 in binary. It works as in school, only easier: each digit is 0 or 1. So you either write the number down, moved to the left, or you don’t.

![Figure](img/WEEK026-FIG01.svg)

So a multiplication is many additions. The processor has a large circuit that adds all these rows at almost the same time. It needs about three beats, and an addition needs one.

Look at the length of the result. Two numbers with 4 bits gave a result with 8 bits. **A product can need twice as many bits.** With 32 bits it can need 64. That is the reason for everything that follows.

---

## Part 2: imul: the one you will use

| **Instruction**     | **Meaning**                                |
| ------------------- | ------------------------------------------ |
| `imul eax, ecx`     | `eax` becomes `eax` × `ecx`                |
| `imul eax, ecx, 12` | `eax` becomes `ecx` × 12, and `ecx` stays  |
| `imul eax, [Width]` | `eax` becomes `eax` × the number in memory |

The second form is the only usual instruction with three operands. The result has the same size as the register. If it doesn’t fit, the front is lost, and CF and OF become 1.

The `i` stands for *integer*, a whole number with a sign. But you can also use it for numbers without a sign. The lower half of the product is the same in both cases, just as it was with `add`.

### `imul`: *signed multiply*

Multiplies, and minds the sign. With two operands the product replaces the first one. With three operands the first one gets the product of the other two.

**Flags it changes:** CF and OF are 1 if the result did not fit. ZF and SF mean nothing.

**`WEEK026/steps/imul.asm`**

```nasm
  mov       eax, 7                                              ; load the first number
  mov       ecx, -3                                             ; load the second number
  imul      eax, ecx                                            ; multiply both
  imul      edx, ecx, 10                                        ; ten times ecx into edx
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**            | **What it does**                                             |
| -------- | ------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 7`        | It puts the number 7 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, -3`       | It puts the number -3 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `imul eax, ecx`     | It multiplies `eax` by the number in `ecx`. The product stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 33       | `imul edx, ecx, 10` | It multiplies the number in `ecx` by 10 and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 34       | `ret`               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 26 imul
```

| **Step** | **Instruction**     | **`eax`** | **`ecx`** | **`edx`** | **`CF`** | **`OF`** |
| -------- | ------------------- | --------- | --------- | --------- | -------- | -------- |
|          | at `main`           | `?`       | `?`       | `?`       | `?`      | `?`      |
| 1        | `mov eax, 7`        | `7`       | `?`       | `?`       | `?`      | `?`      |
| 2        | `mov ecx, -3`       | `7`       | `-3`      | `?`       | `?`      | `?`      |
| 3        | `imul eax, ecx`     | `-21`     | `-3`      | `?`       | `0`      | `0`      |
| 4        | `imul edx, ecx, 10` | `-21`     | `-3`      | `-30`     | `0`      | `0`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff79c23145a <main+10>:  imul   eax,ecx
(gdb) info registers eax ecx eflags
eax            0x7                 7
ecx            0xfffffffd          -3
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers eax ecx eflags
eax            0xffffffeb          -21
ecx            0xfffffffd          -3
eflags         0x286               [ PF SF IF ]
```

**Look:** Step 3: 7 × −3 = −21. In step 4 both factors stay, and the result goes to `edx`. CF and OF are 0, because both products fit. ZF and SF mean nothing after a multiplication.

**In a game:** Speed times time, and the place of a tile: row times width.

---

## Part 3: mul: when you need all bits

`mul ecx` has only one operand, and three hidden partners. It multiplies `eax` by `ecx` and puts the result, with 64 bits, into **two** registers: the lower half into `eax` and the upper half into `edx`. We write this pair as `edx:eax`.

![Figure](img/WEEK026-FIG02.svg)

*`mul ecx` writes two registers.*

This program multiplies 3,000,000,000 by 4 in three ways:

**`WEEK026/wide.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LARGE                         equ 3000000000                    ; a number near the end of 32 bits

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Short:
  db        "imul eax   %u", 10, 0                              ; line for 32 bits
Text_Pair:
  db        "mul        %08X %08X", 10, 0                       ; line for the two halves
Text_Long:
  db        "imul rax   %llu", 10, 0                            ; line for 64 bits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies 3,000,000,000 by 4.
;
; @details 32 bits are too few, two times 32 bits or 64 bits are enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Short:
  lea       rcx, [Text_Short]                                   ; load address of the line
  mov       eax, LARGE                                          ; load the large number
  imul      eax, eax, 4                                         ; multiply, the front is lost
  mov       edx, eax                                            ; load the result
  call      printf                                              ; show it
.main_Pair:
  mov       eax, LARGE                                          ; load the large number
  mov       ecx, 4                                              ; load 4
  mul       ecx                                                 ; multiply into edx and eax
  mov       r8d, eax                                            ; load the lower half
  lea       rcx, [Text_Pair]                                    ; load address of the line
  call      printf                                              ; show both
.main_Long:
  lea       rcx, [Text_Long]                                    ; load address of the line
  mov       eax, LARGE                                          ; load the large number
  imul      rax, rax, 4                                         ; multiply with 64 bits
  mov       rdx, rax                                            ; load the result
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 wide.asm
PS> gcc wide.obj -o wide.exe
PS> .\wide.exe
imul eax   3410065408
mul        00000002 CB417800
imul rax   12000000000
```

The right result is 12,000,000,000. It needs 34 bits.

- `imul` with 32 bits loses the front.
- `mul` gives `00000002 CB417800`. The 2 in `edx` is worth 2 × 4,294,967,296. Add `0xCB417800`, which is 3,410,065,408, and you have 12,000,000,000.
- `imul` with 64 bits has enough room. That is the easiest way on our processor.

> **Watch out**
>
> `mul` destroys `edx`, and nothing in the instruction tells you so. If a number in `edx` disappears for no reason, look for a `mul` or a `div`.

### `mul`: *multiply without a sign*

Multiplies `eax` by its only operand. The product has 64 bits, so it lies in two registers: the upper half in `edx`, the lower half in `eax`.

**Flags it changes:** CF and OF are 1 if the upper half is needed. ZF and SF mean nothing.

**`WEEK026/steps/mul.asm`**

```nasm
  mov       eax, 3000000000                                     ; three billion
  mov       ecx, 2                                              ; the factor
  mul       ecx                                                 ; the result needs 33 bits
  mov       eax, 7                                              ; a small number
  mul       ecx                                                 ; the result fits
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**              | **What it does**                                             |
| -------- | --------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 3000000000` | It puts the number 3000000000 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 2`          | It puts the number 2 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mul ecx`             | It multiplies `eax` by the number in `ecx`. The product can be twice as long, so it needs two registers: the lower half goes into `eax`, the upper half into `edx`. The old number in `edx` is gone. |
| 33       | `mov eax, 7`          | It puts the number 7 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 34       | `mul ecx`             | It multiplies `eax` by the number in `ecx`. The product can be twice as long, so it needs two registers: the lower half goes into `eax`, the upper half into `edx`. The old number in `edx` is gone. |
| 35       | `ret`                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 26 mul
```

| **Step** | **Instruction**       | **`edx`** | **`eax`**    | **`ecx`** | **`CF`** |
| -------- | --------------------- | --------- | ------------ | --------- | -------- |
|          | at `main`             | `?`       | `?`          | `?`       | `?`      |
| 1        | `mov eax, 3000000000` | `?`       | `3000000000` | `?`       | `?`      |
| 2        | `mov ecx, 2`          | `?`       | `3000000000` | `2`       | `?`      |
| 3        | `mul ecx`             | `1`       | `1705032704` | `2`       | `1`      |
| 4        | `mov eax, 7`          | `1`       | `7`          | `2`       | `1`      |
| 5        | `mul ecx`             | `0`       | `14`         | `2`       | `0`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff78239145a <main+10>:  mul    ecx
(gdb) info registers edx eax ecx eflags
edx            0x79dd30            7986480
eax            0xb2d05e00          -1294967296
ecx            0x2                 2
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers edx eax ecx eflags
edx            0x1                 1
eax            0x65a0bc00          1705032704
ecx            0x2                 2
eflags         0xa07               [ CF PF IF OF ]
```

**Look:** 6 billion is too large for 32 bits. `edx` is 1, and that 1 is worth 4,294,967,296. Add the 1,705,032,704 in `eax`, and you have 6,000,000,000. CF is 1: the upper half is needed. In step 5 `edx` becomes 0. `mul` always overwrites it!

**In a game:** Random numbers are often made by a multiplication that does not fit.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK026`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK026
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [change.asm](change.asm) | Solution: counts the coins for some money. *(solution of an exercise)* |
| [clock.asm](clock.asm) | Turns seconds into hours, minutes and seconds. |
| [crash.asm](crash.asm) | Divides by zero. The processor refuses. *(solution of an exercise)* |
| [digits.asm](digits.asm) | Solution: adds the digits of 507. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [seconds.asm](seconds.asm) | Solution: turns 3 minutes and 25 seconds into seconds. *(solution of an exercise)* |
| [tile.asm](tile.asm) | Solution: on which tile does the player stand? *(solution of an exercise)* |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |
| [wide.asm](wide.asm) | Multiplies two large numbers in three ways. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK026a.md](WEEK026a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [20-multiply.pdf](../textbook/steps/20-multiply.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A product can need twice as many bits.
2. `imul` is the one you will use most.
3. `mul` writes `edx` and `eax`.
4. Check `edx` whenever a number disappears for no reason.

---

## Additional Resources

- [Slides of this week](WEEK026-SLIDES.pdf)
- [Every step in GDB](WEEK026a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/20-multiply.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 25](../WEEK025/WEEK025.md) | [All weeks](../README.md#syllabus) | [Week 27](../WEEK027/WEEK027.md)
