# Week 59: Floating-Point Numbers: Sign, Exponent and Fraction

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

- Cut a number with a point into sign, exponent and fraction
- Calculate with the xmm registers
- Say why ten times 0.1 is not 1
- Convert between whole numbers and floats without surprises

This week belongs to **Chapter 43: Numbers with a point, bit by bit** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 58

Last week was about *Sorting: Quicksort, the Race and Binary Search*. You should be able to explain these sentences in your own words:

- Quicksort splits the list at one element
- A bad split makes it slow
- The best plan depends on the data
- Binary search halves the list with every question, but it must be sorted

---

A player doesn’t walk 3 meters or 4 meters. They walk 3.27 meters. Until now all our numbers were whole. A 3D engine needs numbers with a point for places, angles and distances. The processor has registers and instructions just for them.

---

## Part 1: Places behind the point

In a decimal number the places in front of the point are worth 1, 10, 100. Behind the point they are worth a tenth, a hundredth, a thousandth. In binary it is the same with 2: **one half, one quarter, one eighth**, and so on.

|     |     |     |       |     |     |     |
| --- | --- | --- | ----- | --- | --- | --- |
| 4   | 2   | 1   | point | 1/2 | 1/4 | 1/8 |
| 1   | 0   | 1   | .     | 1   | 0   | 1   |

This is 4 + 1 + 1/2 + 1/8 = 5.625. So binary can write halves, quarters and eighths, and all their sums.

But what about one tenth? 1/16 is 0.0625, too little. Add 1/32, that is 0.09375. Add 1/256, that is 0.09765625. You get nearer and nearer, but you never arrive. In binary one tenth is

> `0.0 0011 0011 0011 0011 0011 …`

and it never ends. You know this from school: 1/3 is 0.3333… and never ends in decimal. Each number system has such fractions. **In binary one tenth is one of them.**

---

## Part 2: The point can move

How does one put such a number into 32 bits? You could decide: 16 bits in front of the point and 16 behind it. The original Doom did exactly that. But then the largest number is 32,767, and the smallest step is always the same.

Scientists have a better way for very large and very small numbers. The distance to the sun is 150,000,000,000 meters. They write 1.5 × 10<sup>11</sup>. One digit in front of the point, and a second number that says how far the point moves. Binary can do that, too:

> `10.1` in binary is 2.5, and it is `1.01` × 2<sup>1</sup>

A number like this is called a floating-point number, or float, because the point can move. Its 32 bits have three parts:

![Figure](img/WEEK059-FIG01.svg)

*A float with 32 bits.*

- The sign: 0 for plus, 1 for minus.
- The exponent: how far the point moves. It is stored **plus 127**, so that small numbers need no sign of their own. 127 means “don’t move”, 128 means one place to the right, 126 one place to the left.
- The fraction: everything behind the point. The 1 in front of it is not stored. It is always there, so why waste a bit?

Let us calculate one by hand: −2.5. The sign is 1. In binary it is `1.01` × 2<sup>1</sup>, so the exponent is 1 + 127 = 128, which is `1000 0000`. The fraction is `01` and then 21 zeros. Together:

> `1 10000000 01000000000000000000000` = `1100 0000 0010 0000 …` = `C0200000`

The program `bits` cuts three numbers into these parts with the shifts and masks from chapter 21:

**`WEEK059/bits.asm`**

```nasm
  mov       r12d, [rax+rbx*4]                                   ; load the bits, not the number
  mov       edx, r12d                                           ; load all bits
  mov       r8d, r12d                                           ; load them again
  shr       r8d, 31                                             ; keep only the sign
  mov       r9d, r12d                                           ; load them again
  shr       r9d, 23                                             ; move the exponent to the right
  and       r9d, 0xFF                                           ; keep its 8 bits
```

**`WEEK059/bits.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Numbers:
  dd        1.0, -2.5, 0.1                                      ; three numbers with a point
Text:
  db        "%08X  sign %d  exponent %3d  ", 0                  ; first part of a line
Text_Rest:
  db        "fraction %06X", 10, 0                              ; second part of a line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the bits of three floats.
;
; @details 1 bit for the sign, 8 for the exponent, 23 for the fraction.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Numbers]                                      ; load address of the list
  mov       r12d, [rax+rbx*4]                                   ; load the bits, not the number
  mov       edx, r12d                                           ; load all bits
  mov       r8d, r12d                                           ; load them again
  shr       r8d, 31                                             ; keep only the sign
  mov       r9d, r12d                                           ; load them again
  shr       r9d, 23                                             ; move the exponent to the right
  and       r9d, 0xFF                                           ; keep its 8 bits
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Text_Rest]                                    ; load address of the line
  mov       edx, r12d                                           ; load all bits
  and       edx, 0x7FFFFF                                       ; keep the lowest 23 bits
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next number
  cmp       ebx, 3                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 bits.asm
PS> gcc bits.obj -o bits.exe
PS> .\bits.exe
3F800000  sign 0  exponent 127  fraction 000000
C0200000  sign 1  exponent 128  fraction 200000
3DCCCCCD  sign 0  exponent 123  fraction 4CCCCD
```

The second line is exactly what we calculated. And look at the last line. The pattern `CCCC` would go on for ever, but the bits are at their end, so the last digit is rounded up to `D`. **The number in your program is not 0.1.** It is 0.100000001490116…

This format is a worldwide standard with the name IEEE 754. Nearly every computer uses it.

| **Kind**         | **Bits** | **Exact digits** | **Used for**          |
| ---------------- | -------- | ---------------- | --------------------- |
| float, *single*  | 32       | about 7          | games, graphics       |
| double, *double* | 64       | about 15         | science, and `printf` |

> **Look deeper**
>
> Two exponents have a special meaning. If all 8 bits are 1 and the fraction is 0, the number is *infinity*. That is what you get for 1 divided by 0. No crash! If the fraction isn’t 0, it is a *NaN*, “not a number”, for example 0 divided by 0, or the root of −1. A NaN is not even equal to itself. If every bit except the sign is 0, the number is 0. So there are two zeros, plus 0 and minus 0, and they are equal.

---

## Part 3: The Programs of This Week

All programs of this chapter lie in the folder `WEEK059`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK059
```

| Program | What it does |
| --- | --- |
| [average.asm](average.asm) | Solution: the average of a list. *(solution of an exercise)* |
| [bits.asm](bits.asm) | Cuts three numbers with a point into their parts. |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [convert.asm](convert.asm) | From whole numbers to floats and back. |
| [divide.asm](divide.asm) | Calculates with numbers that have a point. |
| [fall.asm](fall.asm) | Solution: a stone falls from two meters. *(solution of an exercise)* |
| [far.asm](far.asm) | Solution: the straight way between two points. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [tenth.asm](tenth.asm) | Adds one tenth ten times. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 average.asm
PS> gcc average.obj -o average.exe
PS> .\average.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK059a.md](WEEK059a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [43-floats.pdf](../textbook/steps/43-floats.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A float has a sign, an exponent and a fraction.
2. The point can move, and the exponent says how far.
3. A float has 32 bits, a double has 64.
4. 0.1 has no exact form in binary.

---

## Additional Resources

- [Slides of this week](WEEK059-SLIDES.pdf)
- [Every step in GDB](WEEK059a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/43-floats.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 58](../WEEK058/WEEK058.md) | [All weeks](../README.md#syllabus) | [Week 60](../WEEK060/WEEK060.md)
