# Week 19: Adding and Subtracting: add, sub, inc, dec and neg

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

- Add and subtract with registers and numbers
- Use `inc`, `dec` and `neg`
- Trace a program that calculates
- Say what happens when a number leaves its box

This week belongs to **Chapter 15: Adding and subtracting** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 18

Last week was about *Encoding: How an Instruction Becomes Bytes*. You should be able to explain these sentences in your own words:

- An instruction has up to four parts: prefix, opcode, ModRM and numbers
- ModRM names the registers
- REX opens the way to 64 bits and to `r8` to `r15`
- Numbers inside instructions are little-endian too
- Shorter instructions need less room in the cache

---

Until now your programs only moved numbers around. In chapter 6 you built a machine that adds. Now you will use it.

---

## Part 1: add

![Figure](img/WEEK019-FIG01.svg)

In words: *add 3 to eax, and keep the result in eax.*

`add` has two operands, but an addition has three numbers: two that go in, and one that comes out. So one place must be used twice. It is the first one. The old number in it is replaced.

In school you would write *x = x + 3*. That looks impossible as an equation, because no number is three larger than itself. Here it is not an equation. It is an order with a before and an after:

![Figure](img/WEEK019-FIG02.svg)

*The result replaces the first number.*

The second operand can also be a register or a place in memory:

| **Instruction** | **Meaning**                                  |
| --------------- | -------------------------------------------- |
| `add eax, 3`    | `eax` becomes `eax` + 3                      |
| `add eax, ecx`  | `eax` becomes `eax` + `ecx`, and `ecx` stays |
| `add eax, eax`  | `eax` is doubled                             |

### `add`: *add*

Adds the second operand to the first one. The sum replaces the first one.

**Flags it changes:** it sets some. They have a chapter of their own, chapter 17.

**`WEEK019/steps/add.asm`**

```nasm
  mov       eax, 40                                             ; load the first number
  mov       ecx, 2                                              ; load the second number
  add       eax, ecx                                            ; add both
  add       eax, 100                                            ; add a number
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 40`  | It puts the number 40 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 2`   | It puts the number 2 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `add eax, ecx` | It adds the number in `ecx` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 33       | `add eax, 100` | It adds the number 100 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 19 add
```

| **Step** | **Instruction** | **`eax`** | **`ecx`** |
| -------- | --------------- | --------- | --------- |
|          | at `main`       | `?`       | `?`       |
| 1        | `mov eax, 40`   | `40`      | `?`       |
| 2        | `mov ecx, 2`    | `40`      | `2`       |
| 3        | `add eax, ecx`  | `42`      | `2`       |
| 4        | `add eax, 100`  | `142`     | `2`       |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff63cf9145a <main+10>:  add    eax,ecx
(gdb) info registers eax ecx
eax            0x28                40
ecx            0x2                 2
(gdb) stepi

(gdb) info registers eax ecx
eax            0x2a                42
ecx            0x2                 2
```

**Look:** In step 3 the 40 becomes 42. `ecx` was only read, so it stays 2. Step 4 does the same with a number that stands in the instruction itself.

**In a game:** Points for a hit, a step to the right, health from a medicine.

---

## Part 2: What really happens

You know every part of it already. Follow `add eax, ecx` once more:

1. The multiplexers behind the registers get the numbers 0 and 1. So `eax` and `ecx` lie at the inputs of the ALU.
2. 32 full adders work. The carry runs from bit 0 to bit 31.
3. The multiplexer of the ALU lets the result of the adder through.
4. The clock goes up. The flip-flops of `eax` take over the result, and at the same moment the flags are set.

---

## Part 3: sub

`sub eax, 3` subtracts 3 from `eax`. The order matters: `sub eax, ecx` is `eax` − `ecx`, and not the other way around.

It uses the same adders. In chapter 6 you saw how: one wire turns around all bits of the second number and puts a 1 into the first carry.

> **Stop and predict**
>
> Trace this program. What is in both registers at the end?
>
> ```nasm
>   mov       eax, 10
>   mov       ecx, 4
>   sub       eax, ecx
>   add       ecx, eax
>   add       eax, eax
> ```
>
> | **After line** | **eax** | **ecx** |
> | -------------- | ------- | ------- |
> | 1 and 2        |         |         |
> | 3              |         |         |
> | 4              |         |         |
> | 5              |         |         |

| **After line** | **eax** | **ecx** |
| -------------- | ------- | ------- |
| 1 and 2        | 10      | 4       |
| 3              | 6       | 4       |
| 4              | 6       | 10      |
| 5              | 12      | 10      |

If you had 14 in the last line, you probably used an old number. Line 4 needs `eax` as it is **after** line 3. That is what tracing is for.

### `sub`: *subtract*

Subtracts the second operand from the first one. The order matters: `sub a, b` is a − b.

**Flags it changes:** it sets some. They have a chapter of their own, chapter 17.

**`WEEK019/steps/sub.asm`**

```nasm
  mov       eax, 10                                             ; load the first number
  mov       ecx, 3                                              ; load the second number
  sub       eax, ecx                                            ; subtract the second one
  sub       eax, 7                                              ; subtract a number
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 10`  | It puts the number 10 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 3`   | It puts the number 3 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `sub eax, ecx` | It subtracts the number in `ecx` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 33       | `sub eax, 7`   | It subtracts the number 7 from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 19 sub
```

| **Step** | **Instruction** | **`eax`** | **`ecx`** |
| -------- | --------------- | --------- | --------- |
|          | at `main`       | `?`       | `?`       |
| 1        | `mov eax, 10`   | `10`      | `?`       |
| 2        | `mov ecx, 3`    | `10`      | `3`       |
| 3        | `sub eax, ecx`  | `7`       | `3`       |
| 4        | `sub eax, 7`    | `0`       | `3`       |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff60c9d145a <main+10>:  sub    eax,ecx
(gdb) info registers eax ecx
eax            0xa                 10
ecx            0x3                 3
(gdb) stepi

(gdb) info registers eax ecx
eax            0x7                 7
ecx            0x3                 3
```

**Look:** Step 3 gives 10 − 3 = 7. After step 4 nothing is left, and `eax` is 0.

**In a game:** Damage. And the distance between two things is a subtraction, too.

---

## Part 4: Three short ones

| **Instruction** | **What it does**               | **Name**    |
| --------------- | ------------------------------ | ----------- |
| `inc eax`       | adds 1                         | *increment* |
| `dec eax`       | subtracts 1                    | *decrement* |
| `neg eax`       | turns 5 into −5, and −5 into 5 | *negate*    |

`inc` and `dec` are for counting. You will meet `neg` in the next chapter.

### `inc`: *increment*

Adds 1. It has only one operand.

**Flags it changes:** it sets some. They have a chapter of their own, chapter 17.

**`WEEK019/steps/inc.asm`**

```nasm
  mov       eax, 9                                              ; load a number
  inc       eax                                                 ; add 1
  inc       eax                                                 ; add 1 again
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 9`   | It puts the number 9 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `inc eax`      | It adds 1 to `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 32       | `inc eax`      | It adds 1 to `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 33       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 19 inc
```

| **Step** | **Instruction** | **`eax`** |
| -------- | --------------- | --------- |
|          | at `main`       | `?`       |
| 1        | `mov eax, 9`    | `9`       |
| 2        | `inc eax`       | `10`      |
| 3        | `inc eax`       | `11`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff632ff1455 <main+5>:  inc    eax
(gdb) info registers eax
eax            0x9                 9
(gdb) stepi

(gdb) info registers eax
eax            0xa                 10
```

**Look:** 9 becomes 10, and 10 becomes 11. There is no second number to load.

**In a game:** Counting: the next picture, the next enemy, the next line of a list.

### `dec`: *decrement*

Subtracts 1.

**Flags it changes:** it sets some. They have a chapter of their own, chapter 17.

**`WEEK019/steps/dec.asm`**

```nasm
  mov       eax, 2                                              ; load a number
  dec       eax                                                 ; subtract 1
  dec       eax                                                 ; subtract 1 again
  dec       eax                                                 ; and once more
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 2`   | It puts the number 2 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `dec eax`      | It subtracts 1 from `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 32       | `dec eax`      | It subtracts 1 from `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 33       | `dec eax`      | It subtracts 1 from `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 19 dec
```

|          |                 |           |                  |
| -------- | --------------- | --------- | ---------------- |
| **Step** | **Instruction** | **`eax`** | **`eax`**<br>hex |
|          | at `main`       | `?`       | `?`              |
| 1        | `mov eax, 2`    | `2`       | `0x00000002`     |
| 2        | `dec eax`       | `1`       | `0x00000001`     |
| 3        | `dec eax`       | `0`       | `0x00000000`     |
| 4        | `dec eax`       | `-1`      | `0xFFFFFFFF`     |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff601b01459 <main+9>:  dec    eax
(gdb) info registers eax
eax            0x0                 0
(gdb) stepi

(gdb) info registers eax
eax            0xffffffff          -1
```

**Look:** 2, 1, 0, and then? Step 4 goes below zero. All 32 bits become 1. `gdb` shows you both: as hex `0xFFFFFFFF`, and as a number with a sign −1. Chapter 16 explains why both are right.

**In a game:** Lives, a countdown, and most loops.

### `neg`: *negate*

Turns the sign around: 5 becomes −5, and −5 becomes 5. It calculates 0 − a.

**Flags it changes:** it sets some. They have a chapter of their own, chapter 17.

**`WEEK019/steps/neg.asm`**

```nasm
  mov       eax, 5                                              ; load a number
  neg       eax                                                 ; turn the sign around
  neg       eax                                                 ; and back
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 5`   | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `neg eax`      | It turns the sign of `eax` around: 5 becomes -5, and -5 becomes 5. Writing to `eax` sets the upper half of `rax` to 0. CF becomes 1 if the number was not 0, ZF if the result is 0, and SF if it is below 0. |
| 32       | `neg eax`      | It turns the sign of `eax` around: 5 becomes -5, and -5 becomes 5. Writing to `eax` sets the upper half of `rax` to 0. CF becomes 1 if the number was not 0, ZF if the result is 0, and SF if it is below 0. |
| 33       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 19 neg
```

|          |                 |           |                  |
| -------- | --------------- | --------- | ---------------- |
| **Step** | **Instruction** | **`eax`** | **`eax`**<br>hex |
|          | at `main`       | `?`       | `?`              |
| 1        | `mov eax, 5`    | `5`       | `0x00000005`     |
| 2        | `neg eax`       | `-5`      | `0xFFFFFFFB`     |
| 3        | `neg eax`       | `5`       | `0x00000005`     |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7bd771455 <main+5>:  neg    eax
(gdb) info registers eax
eax            0x5                 5
(gdb) stepi

(gdb) info registers eax
eax            0xfffffffb          -5
```

**Look:** After step 2 the hex number looks strange. That is how −5 looks in memory. After step 3 everything is as before.

**In a game:** A ball hits a wall: its speed to the right becomes the same speed to the left.

---

## Part 5: A formula in small steps

The processor does only one calculation at a time. A longer formula must be cut into steps. Let us calculate *points = 100 + 250 − 30*:

```nasm
  mov       eax, 100                                            ; begin with the first number
  add       eax, 250                                            ; now it is 350
  sub       eax, 30                                             ; now it is 320
```

And with brackets, *(a + b) − (c + d)*? The second bracket needs a box of its own. If `eax` is a, `ecx` is b, `edx` is c and `r8d` is d:

```nasm
  add       eax, ecx                                            ; first bracket
  add       edx, r8d                                            ; second bracket
  sub       eax, edx                                            ; subtract the brackets
```

Ask yourself two questions before each step: **Which box may I overwrite? Which number do I still need?** Most mistakes in assembler come from a number that was overwritten too early.

---

## Part 6: Over the edge

You know from chapter 6 what happens when a sum is too large. The last carry has no place, and the number starts again at 0.

**`WEEK019/wrap.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Byte:
  db        "255 + 1 in a byte   %u", 10, 0                     ; line for the byte
Text_Dword:
  db        "0 - 1 in a dword    %u", 10, 0                     ; line for the dword

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 1 to the largest byte and subtracts 1 from 0.
;
; @details Both numbers run in a circle.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Byte:
  mov       ebx, 255                                            ; load the largest byte
  add       bl, 1                                               ; add 1, but only in the byte
  lea       rcx, [Text_Byte]                                    ; load address of the line
  movzx     edx, bl                                             ; load the byte
  call      printf                                              ; show it
.main_Dword:
  xor       ebx, ebx                                            ; load 0
  sub       ebx, 1                                              ; go one step below 0
  lea       rcx, [Text_Dword]                                   ; load address of the line
  mov       edx, ebx                                            ; load the dword
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 wrap.asm
PS> gcc wrap.obj -o wrap.exe
PS> .\wrap.exe
255 + 1 in a byte   0
0 - 1 in a dword    4294967295
```

255 + 1 in one byte is 0. And 0 − 1 in a dword is 4,294,967,295, the largest number there is. It is a circle in both directions:

![Figure](img/WEEK019-FIG03.svg)

*All numbers of 32 bits on a circle.*

The processor gives no message. If the health of a player is 10 and a hit costs 35, a careless program makes a player with more than four billion health points. This has really happened in games. We will learn how to prevent it in chapter 22.

---

## Part 7: The code of this lesson

**`WEEK019/score.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

START                         equ 100                           ; points at the start
ENEMY                         equ 250                           ; points for an enemy
DAMAGE                        equ 30                            ; points that are lost

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "score %d", 10, 0                                   ; line for the points

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds and subtracts points.
;
; @details ebx holds the points all the time.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, START                                          ; begin with the first points
.main_Add:
  add       ebx, ENEMY                                          ; an enemy is defeated
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the points
  call      printf                                              ; show it
.main_Subtract:
  sub       ebx, DAMAGE                                         ; the player is hit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the points
  call      printf                                              ; show it
.main_One:
  inc       ebx                                                 ; one more point
  inc       ebx                                                 ; and another one
  dec       ebx                                                 ; one point less
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the points
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `push`: puts a number on the stack (chapter 24)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 score.asm
PS> gcc score.obj -o score.exe
PS> .\score.exe
score 350
score 320
score 321
```

Two new things are in it:

- `equ` gives a name to a number. NASM replaces `ENEMY` with 250 before it makes bytes. It takes no memory. A number in the middle of code tells nobody what it means. A name does. In this book such numbers always have a name.
- The points live in `ebx`, because `printf` may change `ecx`, `edx` and some others. `ebx` is safe.

> **Try it**
>
> 1. The player finds a treasure of 1,000 points and pays 45 for a key. Add both, with names.
> 2. Write a program `coins.asm` that gives Windows the money in a purse: three quarters, two dimes and one cent. Don’t calculate it in your head, let the program add.
> 3. Swap `eax` and `ecx` without a third box. Use only `add`, `sub` and `neg`. This is a hard one!

---

## Part 8: Common mistakes

- **`sub eax, ecx` read backwards.** The first one gets smaller.
- **Expecting that `add` changes both.** Only the first operand changes.
- **Mixed sizes.** `add rax, ecx` is not allowed. Both must have the same size.

See every line of the programs of this chapter at work in [WEEK019a.md](WEEK019a.md).

---

## Part 9: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Put the lines in order

The program should end with 130 in `eax`. There is more than one right order! Find two.

```nasm
[  ]  add       eax, eax
[  ]  add       eax, 25
[  ]  mov       eax, 50
[  ]  sub       eax, 10
```

### 2. Fill the gaps

The program calculates (40 + 20) − (10 + 8).

```nasm
mov       eax, 40                   ; first number of bracket 1
_____       eax, 20                 ; finish bracket 1
mov       ecx, 10                   ; first number of bracket 2
add       _____, 8                  ; finish bracket 2
_____       eax, _____              ; bracket 1 minus bracket 2
ret                                 ; return to Windows
```

### 3. Trace it

|     | **After this line** | **`eax`** | **`ecx`** |
| --- | ------------------- | --------- | --------- |
| 1   | `mov ecx, 3`        |           |           |
| 2   | `mov eax, ecx`      |           |           |
| 3   | `add eax, eax`      |           |           |
| 4   | `add eax, ecx`      |           |           |
| 5   | `inc ecx`           |           |           |
| 6   | `sub eax, ecx`      |           |           |
| 7   | `neg ecx`           |           |           |
| 8   | `add eax, ecx`      |           |           |

### 4. Be the repair shop

A player with 100 health is hit for 35 and then finds 25 health. That should be 90. The program gives 125, and NASM finds nothing wrong.

**`WEEK019/broken.asm`**

```nasm
  mov       eax, 100                                            ; load the health
  mov       ecx, 35                                             ; load the damage
  sub       ecx, eax                                            ; subtract the damage
  add       eax, 25                                             ; add the medicine
  ret                                                           ; return to Windows
```

### 5. Build a fence

A yard is 12 meters long and 9 meters wide. Write a program `fence.asm` that gives the length of the fence around it. You need only one `mov` and two `add`.

### 6. Seven times

Calculate 7 × 13 without a multiplication. The slow way needs seven additions. Write `seven.asm` with only three additions and one subtraction.

### 7. For the game

This is the heart of every 2D game: a place and a speed. A player stands at place 100. In every picture they move 8 points to the right. After three pictures a wall pushes them back by 5 points. Write `march.asm` with three names, `START`, `SPEED` and `WALL`. Then change only the line of `SPEED` and see how everything follows.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 10: Review

1. `eax` is 7 and `ecx` is 5. What is in both after `sub eax, ecx`?
2. What does `add eax, eax` do?
3. What is 250 + 10 in `al`?
4. Write the steps for *a − b + 1*. a is in `eax`, b is in `ecx`.
5. What is the difference between `ENEMY equ 250` and a number in memory?
6. *Chapter 6:* How does the ALU subtract with an adder?
7. *Chapter 14:* Why is `add ecx, 3` shorter than `add ecx, 300`?
8. *Chapter 7:* When do the flip-flops of `eax` take over the sum?

---

## Part 11: The Programs of This Week

All programs of this chapter lie in the folder `WEEK019`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK019
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [coins.asm](coins.asm) | Solution: counts the money in a purse. *(solution of an exercise)* |
| [fence.asm](fence.asm) | Solution: how long is a fence around a yard? *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [march.asm](march.asm) | Solution: moves a player to the right. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [score.asm](score.asm) | Counts the points of a player. |
| [seven.asm](seven.asm) | Solution: 7 times 13 without a multiplication. *(solution of an exercise)* |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |
| [wrap.asm](wrap.asm) | Lets a byte and a dword run over their end. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK019a.md](WEEK019a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [15-add.pdf](../textbook/steps/15-add.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. add puts the sum into the first operand.
2. sub takes the second operand away from the first.
3. `inc` and `dec` change a number by one.
4. `neg` turns the sign around.
5. A number that gets too large starts again from the bottom.

---

## Glossary

|                  |                                              |
| ---------------- | -------------------------------------------- |
| **`add`, `sub`** | Add to and subtract from the first operand.  |
| **`inc`, `dec`** | Add 1 and subtract 1.                        |
| **`equ`**        | Gives a name to a number. It makes no bytes. |

---

## Additional Resources

- [Slides of this week](WEEK019-SLIDES.pdf)
- [Every step in GDB](WEEK019a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/15-add.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 18](../WEEK018/WEEK018.md) | [All weeks](../README.md#syllabus) | [Week 20](../WEEK020/WEEK020.md)
