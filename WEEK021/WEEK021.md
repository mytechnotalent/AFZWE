# Week 21: Flags: ZF, SF, CF and OF and How They Are Made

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

- Name the four most important flags
- Say how each one is made from the gates
- Say which flags an addition or a subtraction sets
- Explain the difference between carry and overflow

This week belongs to **Chapter 17: Flags: what the processor remembers about a result** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 20

Last week was about *Numbers Below Zero: Two's Complement, movsx and movzx*. You should be able to explain these sentences in your own words:

- To turn a number around, invert all bits and add 1
- The highest bit of a negative number is 1
- The same bits can mean two numbers, and you decide
- `movsx` copies the sign into the new bits
- `movzx` fills the new bits with zeros

---

A result is a number. But often you don’t want the number. You want to know something **about** it. Was it zero? Was it too large? Is it below zero? The processor answers these questions after every calculation, whether you ask or not. The answers are single bits, called flags.

---

## Part 1: The register rflags

All flags lie in one register, `rflags`. Most of its bits are for the operating system or are not used. These are the ones for us:

| **Flag** | **Name**      | **Bit** | **It is 1 when**                                |
| -------- | ------------- | ------- | ----------------------------------------------- |
| CF       | carry flag    | 0       | the result did not fit, seen **without** a sign |
| ZF       | zero flag     | 6       | the result is zero                              |
| SF       | sign flag     | 7       | the highest bit of the result is 1              |
| OF       | overflow flag | 11      | the result did not fit, seen **with** a sign    |

There is one more that you will see in the debugger, PF, the parity flag. It says if the lowest byte has an even number of ones. It was useful for telephone lines in the 1970s. We don’t need it.

---

## Part 2: How they are made

No program calculates the flags. A few gates sit at the output of the adder and do it at the same time as the sum:

![Figure](img/WEEK021-FIG01.svg)

*The flags are made by a few gates next to the adder.*

- **CF** is simply the carry out of the last full adder. You saw it in chapter 6, as the 1 that had no place.
- **SF** is a copy of the highest bit of the result.
- **ZF** needs all bits. A large OR puts them together. If at least one bit is 1, the OR gives 1. A NOT turns that around.
- **OF** compares the carry **into** the last adder with the carry **out** of it. If they are different, it is 1. One XOR is enough.

---

## Part 3: Too large: two different questions

CF and OF both say “it did not fit”. Why are there two? Because there are two ways to read the bits, as you learned in the last chapter. The processor doesn’t know which one you mean. So it answers both questions, and you look at the one that is right for you.

Take a byte and calculate 100 + 100. The result is `11001000`.

- **Without a sign** that is 200. It fits, because a byte goes up to 255. CF is 0.
- **With a sign** that is −56. Two numbers above zero cannot give a number below zero. It did not fit, because a signed byte only goes up to 127. OF is 1.

Now 200 + 100. The result is `00101100`, which is 44.

- **Without a sign** it is wrong, 300 does not fit. CF is 1.
- **With a sign** the byte 200 means −56. And −56 + 100 is 44. That is correct! OF is 0.

The same bits, the same adder, and two different answers. Both are right.

> **Look deeper**
>
> You can find OF without counting carries. An addition can only go wrong with a sign if both numbers have the **same** sign and the result has the **other** one. A number above zero plus a number below zero always fits, because the result lies between them.

---

## Part 4: Let the processor show it

> **Stop and predict**
>
> Fill in the last four columns before you read on.
>
> | **bytes** | **CF** | **ZF** | **SF** | **OF** |
> | --------- | ------ | ------ | ------ | ------ |
> | 1 + 2     |        |        |        |        |
> | 200 + 100 |        |        |        |        |
> | 100 + 100 |        |        |        |        |
> | 251 + 5   |        |        |        |        |
> | 128 + 128 |        |        |        |        |

**`WEEK021/flags.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PAIRS                         equ 5                             ; number of additions

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Pairs:
  db        1, 2                                                ; nothing special
  db        200, 100                                            ; too large without a sign
  db        100, 100                                            ; too large with a sign
  db        251, 5                                              ; the result is 0
  db        128, 128                                            ; everything at once
Text_Sum:
  db        "%3d + %3d = %3d", 0                                ; line for the numbers
Text_Flags:
  db        "   CF %d  ZF %d", 0                                ; line for two flags
Text_More:
  db        "  SF %d  OF %d", 10, 0                             ; line for two more

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Flags:
  resb      4                                                   ; one byte for each flag

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds pairs of bytes and shows the flags.
;
; @details The flags are stored right after the addition, because the next one changes them.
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
  lea       rbx, [Pairs]                                        ; load address of the first pair
  mov       r12d, PAIRS                                         ; load the number of pairs
.main_Add:
  mov       al, [rbx]                                           ; load the first number
  add       al, [rbx+1]                                         ; add the second one
  setc      [Flags]                                             ; store the carry flag
  setz      [Flags+1]                                           ; store the zero flag
  sets      [Flags+2]                                           ; store the sign flag
  seto      [Flags+3]                                           ; store the overflow flag
  movzx     r13d, al                                            ; keep the sum
.main_Show:
  lea       rcx, [Text_Sum]                                     ; load address of the line
  movzx     edx, byte [rbx]                                     ; load the first number
  movzx     r8d, byte [rbx+1]                                   ; load the second number
  mov       r9d, r13d                                           ; load the sum
  call      printf                                              ; show it
  lea       rcx, [Text_Flags]                                   ; load address of the line
  movzx     edx, byte [Flags]                                   ; load the carry flag
  movzx     r8d, byte [Flags+1]                                 ; load the zero flag
  call      printf                                              ; show it
  lea       rcx, [Text_More]                                    ; load address of the line
  movzx     edx, byte [Flags+2]                                 ; load the sign flag
  movzx     r8d, byte [Flags+3]                                 ; load the overflow flag
  call      printf                                              ; show it
  add       rbx, 2                                              ; go to the next pair
  dec       r12d                                                ; count down
  jnz       .main_Add                                           ; repeat for all pairs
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
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `jnz`: jumps if they were different (chapter 22)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 flags.asm
PS> gcc flags.obj -o flags.exe
PS> .\flags.exe
  1 +   2 =   3   CF 0  ZF 0  SF 0  OF 0
200 + 100 =  44   CF 1  ZF 0  SF 0  OF 0
100 + 100 = 200   CF 0  ZF 0  SF 1  OF 1
251 +   5 =   0   CF 1  ZF 1  SF 0  OF 0
128 + 128 =   0   CF 1  ZF 1  SF 0  OF 1
```

The last two are interesting. 251 + 5 is 256, and the byte becomes 0. So ZF is 1 and CF is 1. But with a sign 251 is −5, and −5 + 5 = 0 is completely right. So OF is 0.

128 + 128 is wrong in both ways. With a sign it is −128 + −128 = −256, and that does not fit either.

---

## Part 5: The Programs of This Week

All programs of this chapter lie in the folder `WEEK021`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK021
```

| Program | What it does |
| --- | --- |
| [answer.asm](answer.asm) | Solution: is 19 + 23 equal to 42? *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [defeated.asm](defeated.asm) | Solution: counts the enemies without health. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [flags.asm](flags.asm) | Shows four flags after additions of bytes. |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 answer.asm
PS> gcc answer.obj -o answer.exe
PS> .\answer.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK021a.md](WEEK021a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [17-flags.pdf](../textbook/steps/17-flags.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. ZF is 1 if the result is 0.
2. SF is a copy of the highest bit.
3. CF says that an unsigned result did not fit.
4. OF says that a signed result did not fit.

---

## Additional Resources

- [Slides of this week](WEEK021-SLIDES.pdf)
- [Every step in GDB](WEEK021a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/17-flags.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 20](../WEEK020/WEEK020.md) | [All weeks](../README.md#syllabus) | [Week 22](../WEEK022/WEEK022.md)
