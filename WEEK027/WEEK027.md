# Week 27: Dividing: div, idiv, Remainders and Division by Zero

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

- Multiply with `imul`
- Divide with `div` and use what is left over
- Explain why `edx` must be prepared
- Say why a division by zero ends your program

This week belongs to **Chapter 20: Multiplying and dividing** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 26

Last week was about *Multiplying: imul, mul and Results in Two Registers*. You should be able to explain these sentences in your own words:

- A product can need twice as many bits
- `imul` is the one you will use most
- `mul` writes `edx` and `eax`
- Check `edx` whenever a number disappears for no reason

---

## Part 1: div: two results

A division of whole numbers has two results. 17 divided by 5 is 3, and 2 is left over. The first is called quotient and the second one remainder.

`div ecx` also works with the pair. It divides `edx:eax` by `ecx`. The quotient goes into `eax`, and the remainder into `edx`:

![Figure](img/WEEK027-FIG01.svg)

*`div ecx` reads a pair and writes two results.*

Your number usually has only 32 bits and lies in `eax`. Then `edx` is the upper half of the number, and it must be 0. **You** have to do that:

```nasm
  mov       eax, 17                                             ; number to divide
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, 5                                              ; divide by 5
  div       ecx                                                 ; eax is 3, edx is 2
```

> **Stop and predict**
>
> Somebody forgets `xor edx, edx`, and `edx` holds 1 by chance. Which number does the processor divide by 5?
>
> My answer: \_\_\_\_\_\_\_\_

It divides 1 × 4,294,967,296 + 17. The result is 858,993,462, and it is hard to see where that comes from. If `edx` had been 5 or more, the quotient would not fit into `eax`, and the processor would refuse.

For numbers with a sign use `idiv`. There `edx` must be filled with copies of the sign. The instruction `cdq` does that: it sign-extends `eax` into `edx`. So for signed numbers write `cdq` and `idiv ecx`.

### `div`: *divide without a sign*

Divides the number in `edx` and `eax` together by its operand. The result goes into `eax`, and what is left over goes into `edx`.

**Flags it changes:** All of them are left without a meaning.

**`WEEK027/steps/div.asm`**

```nasm
  mov       eax, 17                                             ; load the number
  mov       edx, 0                                              ; the upper half must be 0
  mov       ecx, 5                                              ; load the divisor
  div       ecx                                                 ; divide
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 17`  | It puts the number 17 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov edx, 0`   | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 32       | `mov ecx, 5`   | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 33       | `div ecx`      | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 27 div
```

| **Step** | **Instruction** | **`eax`** | **`edx`** | **`ecx`** |
| -------- | --------------- | --------- | --------- | --------- |
|          | at `main`       | `?`       | `?`       | `?`       |
| 1        | `mov eax, 17`   | `17`      | `?`       | `?`       |
| 2        | `mov edx, 0`    | `17`      | `0`       | `?`       |
| 3        | `mov ecx, 5`    | `17`      | `0`       | `5`       |
| 4        | `div ecx`       | `3`       | `2`       | `5`       |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff72882145f <main+15>:  div    ecx
(gdb) info registers eax edx ecx
eax            0x11                17
edx            0x0                 0
ecx            0x5                 5
(gdb) stepi

(gdb) info registers eax edx ecx
eax            0x3                 3
edx            0x2                 2
ecx            0x5                 5
```

**Look:** 17 / 5 is 3, and 2 is left over. Both registers have new numbers after a single step. Forget step 2, and the number to divide is not 17 but something huge.

**In a game:** Splitting points into digits: divide by 10, and the remainder is the last digit.

---

## Part 2: Dividing by zero

What is 10 divided by 0? There is no answer. So the processor refuses. It stops at the instruction and jumps into the kernel, and the kernel ends the program:

```powershell
PS> .\crash.exe
PS> $LASTEXITCODE
-1073741676
```

This strange number is `0xC0000094` in hex, seen with a sign. Windows uses it for exactly this mistake. Here is what you know from chapter 16, in real life.

Something stranger happens if the quotient doesn’t fit into `eax`. The processor refuses that too, and Windows tells your program. But GCC has put a small piece of code into it that catches this case and says “try again”. So the same `div` is tried again, and again, without end. The program hangs, and one core works at full speed for nothing. Stop it with `Ctrl` and `C`.

The rule for your programs: **know that the divisor is not zero before you divide.** If it comes from a player or a file, check it first.

### `cdq`: *convert doubleword to quadword*

Fills `edx` with the sign of `eax`: with 0 if it is above or equal to zero, with ones if it is below. It is made for the next instruction.

**Flags it changes:** none.

**`WEEK027/steps/cdq.asm`**

```nasm
  mov       eax, -17                                            ; a number below zero
  cdq                                                           ; copy its sign into edx
  mov       eax, 17                                             ; a number above zero
  cdq                                                           ; copy its sign into edx
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, -17` | It puts the number -17 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cdq`          | It fills `edx` with copies of the sign of `eax`: 0 if `eax` is not below zero, and all ones if it is. This prepares `idiv`. No flag changes. |
| 32       | `mov eax, 17`  | It puts the number 17 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 33       | `cdq`          | It fills `edx` with copies of the sign of `eax`: 0 if `eax` is not below zero, and all ones if it is. This prepares `idiv`. No flag changes. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 27 cdq
```

|          |                 |           |           |                  |
| -------- | --------------- | --------- | --------- | ---------------- |
| **Step** | **Instruction** | **`eax`** | **`edx`** | **`edx`**<br>hex |
|          | at `main`       | `?`       | `?`       | `?`              |
| 1        | `mov eax, -17`  | `-17`     | `?`       | `?`              |
| 2        | `cdq`           | `-17`     | `-1`      | `0xFFFFFFFF`     |
| 3        | `mov eax, 17`   | `17`      | `-1`      | `0xFFFFFFFF`     |
| 4        | `cdq`           | `17`      | `0`       | `0x00000000`     |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7b2d61455 <main+5>:  cdq
(gdb) info registers eax edx
eax            0xffffffef          -17
edx            0x7cdd10            8183056
(gdb) stepi

(gdb) info registers eax edx
eax            0xffffffef          -17
edx            0xffffffff          -1
```

**Look:** In step 2 all bits of `edx` become 1. Together `edx` and `eax` are now −17 with 64 bits. In step 4 `edx` becomes 0.

**In a game:** Always directly before `idiv`.

### `idiv`: *signed divide*

Divides like `div`, but it minds the sign.

**Flags it changes:** All of them are left without a meaning.

**`WEEK027/steps/idiv.asm`**

```nasm
  mov       eax, -17                                            ; load a number below zero
  cdq                                                           ; fill edx with its sign
  mov       ecx, 5                                              ; load the divisor
  idiv      ecx                                                 ; divide with a sign
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, -17` | It puts the number -17 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cdq`          | It fills `edx` with copies of the sign of `eax`: 0 if `eax` is not below zero, and all ones if it is. This prepares `idiv`. No flag changes. |
| 32       | `mov ecx, 5`   | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 33       | `idiv ecx`     | It divides the number in `edx` and `eax` together by the number in `ecx`, with a sign. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 27 idiv
```

| **Step** | **Instruction** | **`eax`** | **`edx`** | **`ecx`** |
| -------- | --------------- | --------- | --------- | --------- |
|          | at `main`       | `?`       | `?`       | `?`       |
| 1        | `mov eax, -17`  | `-17`     | `?`       | `?`       |
| 2        | `cdq`           | `-17`     | `-1`      | `?`       |
| 3        | `mov ecx, 5`    | `-17`     | `-1`      | `5`       |
| 4        | `idiv ecx`      | `-3`      | `-2`      | `5`       |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff66763145b <main+11>:  idiv   ecx
(gdb) info registers eax edx ecx
eax            0xffffffef          -17
edx            0xffffffff          -1
ecx            0x5                 5
(gdb) stepi

(gdb) info registers eax edx ecx
eax            0xfffffffd          -3
edx            0xfffffffe          -2
ecx            0x5                 5
```

**Look:** −17 / 5 is −3, and −2 is left over. Check it: −3 × 5 + −2 = −17. The result is cut off towards zero. Compare it with `sar`, which rounds down.

**In a game:** The middle between two places, if some of them are below zero.

---

## Part 3: What the remainder is good for

The remainder looks unimportant. In fact it is one of the most useful things in programming:

- **Is a number even?** Divide by 2. The remainder is 0.
- **Going around.** A clock that has 12 hours: 15 divided by 12 leaves 3. A list of 8 pictures that starts again after the last one: divide by 8.
- **Digits.** Divide 507 by 10, and the remainder is 7, the last digit. Do it again with 50, and you get 0, then 5. In this way every program turns numbers into text. You will write it yourself in chapter 35.

---

## Part 4: Division is slow

An addition takes one beat, a multiplication about three. A division takes ten to twenty, or even more on older processors. It can’t be done with one large circuit, because every digit of the result depends on the one before.

If you multiply or divide by 2, 4, 8, 16 and so on, there is a much faster way. You will learn it in the next chapter.

There is one more trick. `lea` calculates addresses, but nobody checks if the result is really used as an address:

```nasm
  lea       eax, [ecx+ecx*4]                                    ; five times ecx
  lea       eax, [ecx*8+3]                                      ; eight times ecx, plus 3
```

One of the two registers can be multiplied by 1, 2, 4 or 8. No flags are changed, and the result can go into another register. You will see this often in fast code.

---

## Part 5: The code of this lesson

7,384 seconds: how many hours, minutes and seconds is that?

**`WEEK027/clock.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SECONDS                       equ 7384                          ; time to show
SIXTY                         equ 60                            ; seconds in a minute

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d:%02d:%02d", 10, 0                               ; line for a time

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Divides twice and uses what is left over.
;
; @details ebx keeps the seconds, r12d keeps the minutes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
.main_Seconds:
  mov       eax, SECONDS                                        ; load the time
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, SIXTY                                          ; load 60
  div       ecx                                                 ; divide, eax is minutes
  mov       ebx, edx                                            ; keep the seconds left over
.main_Minutes:
  xor       edx, edx                                            ; clear the upper half again
  div       ecx                                                 ; divide, eax is hours
  mov       r12d, edx                                           ; keep the minutes left over
.main_Show:
  mov       edx, eax                                            ; load the hours
  mov       r8d, r12d                                           ; load the minutes
  mov       r9d, ebx                                            ; load the seconds
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `call`: goes to a function (chapter 25)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 clock.asm
PS> gcc clock.obj -o clock.exe
PS> .\clock.exe
2:03:04
```

The first division by 60 gives minutes, and the seconds are left over. The second one gives hours, and the minutes are left over. `edx` is cleared **before each** `div`, because the first one has put its remainder there.

> **Try it**
>
> 1. Change the time to 86,399 seconds. What do you expect?
> 2. Write `change.asm`: you have to give back 93 cents. How many quarters, and how many cents are left?
> 3. A picture is 1,920 points wide, and each point has 4 bytes. At which byte does the point in row 10 and column 7 begin? Calculate it with `imul` and `add`.

---

## Part 6: Common mistakes

- **`edx` is not cleared before `div`.** The result is wrong, or the program hangs.
- **`edx` held something important.** `mul` and `div` overwrite it.
- **`div` with a number.** `div 5` does not exist. The divisor must lie in a register or in memory.
- **`div` for numbers below zero.** Use `cdq` and `idiv`.

See every line of the programs of this chapter at work in [WEEK027a.md](WEEK027a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Divide on paper

| **Division** | **Quotient** | **Remainder** |
| ------------ | ------------ | ------------- |
| 17 ÷ 4       |              |               |
| 100 ÷ 9      |              |               |
| 7 ÷ 10       |              |               |
| 255 ÷ 16     |              |               |
| 1,000 ÷ 64   |              |               |

### 2. Put the lines in order

The program should give what is left over when 47 is divided by 5.

```nasm
[  ]  mov       eax, edx
[  ]  mov       eax, 47
[  ]  div       ecx
[  ]  xor       edx, edx
[  ]  mov       ecx, 5
```

### 3. Fill the gaps

12 × 9 − 8

```nasm
mov       eax, 12                   ; load the first number
mov       ecx, 9                    ; load the second number
_____      eax, _____               ; multiply
sub       _____, 8                  ; subtract 8
ret                                 ; return to Windows
```

### 4. Trace it

|     | **After this line** | **`eax`** | **`ecx`** | **`edx`** |
| --- | ------------------- | --------- | --------- | --------- |
| 1   | `mov eax, 29`       |           |           |           |
| 2   | `mov ecx, 8`        |           |           |           |
| 3   | `xor edx, edx`      |           |           |           |
| 4   | `div ecx`           |           |           |           |
| 5   | `imul eax, edx`     |           |           |           |
| 6   | `add eax, ecx`      |           |           |           |
| 7   | `xor edx, edx`      |           |           |           |
| 8   | `div ecx`           |           |           |           |
| 9   | `mov eax, edx`      |           |           |           |

### 5. Be the repair shop

The program should give the average of 10, 20 and 60, which is 30. It never ends. Stop it with `Ctrl` and `C`. What is in `edx` when the `div` begins?

**`WEEK027/broken.asm`**

```nasm
  mov       eax, 10                                             ; load the first number
  mov       ecx, 20                                             ; load the second number
  mov       edx, 60                                             ; load the third number
  add       eax, ecx                                            ; add the second number
  add       eax, edx                                            ; add the third number
  mov       ecx, 3                                              ; three numbers
  div       ecx                                                 ; divide the sum
  ret                                                           ; return to Windows
```

### 6. The way back

`clock` turned seconds into minutes. Write `seconds.asm`, which goes the other way: 3 minutes and 25 seconds.

### 7. Add the digits

Write `digits.asm`. It takes 507, splits it into its digits and adds them. You need two divisions by 10.

### 8. For the game

A 2D world is made of tiles, small squares of 64 × 64 points. The map has 16 tiles in each row. The first tile has number 0, and the numbers go from left to right, row by row. The player stands 200 points from the left and 330 points from the top. Write `tile.asm`: on which tile does the player stand? First find the column and the row. You will need exactly this calculation in chapter 49.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. Where are the two results of `div ecx`?
2. Why can the product of two dwords need 64 bits?
3. `eax` is 100, `edx` is 0 and `ecx` is 7. What is in `eax` and `edx` after `div ecx`?
4. How do you find the last decimal digit of a number?
5. What does `imul eax, ecx, 10` do with `ecx`?
6. What does `lea eax, [ecx+ecx*2]` calculate?
7. *Chapter 16:* What does it mean to sign-extend a number?
8. *Chapter 17:* Which flag says that an unsigned addition did not fit?
9. *Chapter 19:* How do you multiply `eax` by a dword in memory with the name `Width`?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK027`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK027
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

Go to [WEEK027a.md](WEEK027a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [20-multiply.pdf](../textbook/steps/20-multiply.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `div` gives a quotient in `eax` and a remainder in `edx`.
2. Clear `edx` before `div`, use cdq before `idiv`.
3. Division by zero stops the program.
4. The remainder is good for digits, for circles and for even numbers.
5. Division is slow.

---

## Glossary

|               |                                                  |
| ------------- | ------------------------------------------------ |
| **product**   | The result of a multiplication.                  |
| **quotient**  | How often the divisor fits into a number.        |
| **remainder** | What is left over after a division.              |
| **divisor**   | The number by which you divide.                  |
| **`edx:eax`** | Two registers that hold one number with 64 bits. |
| **`cdq`**     | Fills `edx` with copies of the sign of `eax`.    |

---

## Additional Resources

- [Slides of this week](WEEK027-SLIDES.pdf)
- [Every step in GDB](WEEK027a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/20-multiply.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 26](../WEEK026/WEEK026.md) | [All weeks](../README.md#syllabus) | [Week 28](../WEEK028/WEEK028.md)
