# Week 30: Comparing and Jumping: cmp and the Conditional Jumps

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

- Jump to another line, always or only sometimes
- Compare numbers with a sign and without one
- Write “if”, “else”, “and” and “or”
- Keep a number between two limits

This week belongs to **Chapter 22: Comparing and jumping** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 29

Last week was about *Bits: Shifts and Several Things in One Number*. You should be able to explain these sentences in your own words:

- A shift to the left by one place doubles a number
- A shift to the right halves it
- sar keeps the sign, shr does not
- Colors and tiles can share one register

---

Until now your programs ran like a train: first line, second line, third line, end. A game can’t be like that. If the player is hit, something happens. If not, nothing happens. In this chapter the train gets switches in its track.

---

## Part 1: What a jump really is

In chapter 9 you met the instruction pointer `rip`. It holds the address of the next instruction. After every instruction the processor makes it larger by the length of this instruction. So one line follows the other.

A jump is an instruction that writes another address into `rip`. Nothing more. It moves no data and it calculates no result for you. The next instruction is simply fetched from somewhere else.

```nasm
  jmp       .main_Show                                          ; skip the other parts
```

`jmp` always jumps. The name behind it is a label, a name for an address. You have seen many of them already, because every part of our programs begins with one: `.main_Show:` with a colon. A label makes no bytes. It is only a name for the place where the next instruction lies.

![Figure](img/WEEK030-FIG01.svg)

*A jump skips everything between itself and its label.*

In the file a jump does not store the address of its goal. It stores the **distance**, counted from the end of the jump, just like the names of data in chapter 14. If the distance fits into one signed byte, the whole jump needs only two bytes: `EB` and the distance. For longer ways it needs five. NASM chooses the shorter one by itself. And because the distance has a sign, a jump can also go **back**. That is the subject of the next chapter.

---

## Part 2: Jump only if

The interesting jumps look at the flags first. They are called conditional jumps. You know from chapter 17 that every `cmp` subtracts and keeps only the flags. That was the first half of an “if”. Here is the second half:

```nasm
  cmp       eax, 30                                             ; compare the health with 30
  jl        .main_Careful                                       ; branch if it is less
```

Read both lines together, like one sentence: **compare `eax` with 30, jump if it is less.** The first operand of `cmp` is always the one that you talk about. If the condition is not true, the jump does nothing at all, and the next line runs.

### `cmp`: *compare*

Subtracts the second operand from the first one, sets the flags and throws the result away. No register changes.

**Flags it changes:** CF, ZF, SF and OF.

**`WEEK030/steps/cmp.asm`**

```nasm
  mov       eax, 10                                             ; load a number
  cmp       eax, 3                                              ; the second one is smaller
  cmp       eax, 10                                             ; both are equal
  cmp       eax, 25                                             ; the second one is larger
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 10`  | It puts the number 10 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, 3`   | It compares the number in `eax` (4 bytes) with the number 3. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `cmp eax, 10`  | It compares the number in `eax` (4 bytes) with the number 10. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 33       | `cmp eax, 25`  | It compares the number in `eax` (4 bytes) with the number 25. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 cmp
```

| **Step** | **Instruction** | **`eax`** | **`CF`** | **`ZF`** | **`SF`** | **`OF`** |
| -------- | --------------- | --------- | -------- | -------- | -------- | -------- |
|          | at `main`       | `?`       | `?`      | `?`      | `?`      | `?`      |
| 1        | `mov eax, 10`   | `10`      | `?`      | `?`      | `?`      | `?`      |
| 2        | `cmp eax, 3`    | `10`      | `0`      | `0`      | `0`      | `0`      |
| 3        | `cmp eax, 10`   | `10`      | `0`      | `1`      | `0`      | `0`      |
| 4        | `cmp eax, 25`   | `10`      | `1`      | `0`      | `1`      | `0`      |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff725ba145b <main+11>:  cmp    eax,0x19
(gdb) info registers eax eflags
eax            0xa                 10
eflags         0x246               [ PF ZF IF ]
(gdb) stepi

(gdb) info registers eax eflags
eax            0xa                 10
eflags         0x283               [ CF SF IF ]
```

**Look:** `eax` is 10 in every row. Only the flags tell what happened. Equal: ZF. First one smaller: CF, and here SF too.

**In a game:** It stands in front of nearly every decision of a game.

### `jmp`: *jump*

Goes on at another place. It asks no question.

**Flags it changes:** none.

**`WEEK030/steps/jmp.asm`**

```nasm
  mov       eax, 1                                              ; load a number
  jmp       .main_Far                                           ; go on at another place
  mov       eax, 99                                             ; this line never runs
.main_Far:
  add       eax, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 1`    | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `jmp .main_Far` | It jumps to `.main_Far`, always, without a question. The program goes on there. No flag changes. |
| 32       | `mov eax, 99`   | It puts the number 99 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 33       | `.main_Far:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Far`. |
| 34       | `add eax, 1`    | It adds the number 1 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 35       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 jmp
```

| **Step** | **Instruction** | **`rip`**     | **`eax`** |
| -------- | --------------- | ------------- | --------- |
|          | at `main`       | `main`        | `?`       |
| 1        | `mov eax, 1`    | `main+5`      | `1`       |
| 2        | `jmp .main_Far` | `.main_Far`   | `1`       |
| 3        | `add eax, 1`    | `.main_Far+3` | `2`       |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7d9a21455 <main+5>:  jmp    0x7ff7d9a2145c <main.main_Far>
(gdb) info registers eax rip
eax            0x1                 1
rip            0x7ff7d9a21455      0x7ff7d9a21455 <main+5>
(gdb) stepi

(gdb) info registers eax rip
eax            0x1                 1
rip            0x7ff7d9a2145c      0x7ff7d9a2145c <main.main_Far>
```

**Look:** Look at `rip`. `main+5` is the `jmp`. After it the processor stands at the label `.main_Far`, not at `main+7`. The `mov eax, 99` lies in between and never runs. `gdb` writes the full name of the label, `main.main_Far`.

**In a game:** The end of the loop that draws one frame after the other jumps back to its start.

---

## Part 3: Two families

There are two sets of jumps, one for numbers with a sign and one for numbers without. You know why: `FFFFFFFF` can mean −1 or 4,294,967,295, and only you know which one you mean. The processor asks different flags for the two cases.

| **After `cmp a, b`**  | **With a sign** | **Which flags?**        | **Without a sign** | **Which flags?**  |
| --------------------- | --------------- | ----------------------- | ------------------ | ----------------- |
| a is equal to b       | `je`            | ZF = 1                  | `je`               | ZF = 1            |
| a is not equal to b   | `jne`           | ZF = 0                  | `jne`              | ZF = 0            |
| a is less than b      | `jl`            | SF is not OF            | `jb`               | CF = 1            |
| a is less or equal    | `jle`           | ZF = 1, or SF is not OF | `jbe`              | CF = 1 or ZF = 1  |
| a is greater than b   | `jg`            | ZF = 0, and SF is OF    | `ja`               | CF = 0 and ZF = 0 |
| a is greater or equal | `jge`           | SF is OF                | `jae`              | CF = 0            |

The letters help you to remember them. **l** is *less* and **g** is *greater*: these words are for numbers with a sign. **b** is *below* and **a** is *above*: they are for numbers without a sign, such as addresses. **e** is *equal* and **n** is *not*.

> **Look deeper**
>
> Why “SF is not OF”? If a is less than b, then a − b is below zero, and SF is 1. But sometimes the result does not fit, and then its sign is wrong. Exactly in this case OF is 1. So if OF is 0, believe SF. If OF is 1, believe the opposite. An XOR of both flags gives the true answer in every case. The processor has this one gate next to the flags.

There are also jumps that look at a single flag: `jz` and `jnz` for ZF, `js` and `jns` for SF, `jc` and `jnc` for CF, `jo` and `jno` for OF. `jz` and `je` are the same instruction with the same bytes. We write `je` after `cmp` and `jz` after a calculation, because it reads better.

This program compares −1 with 1 in both ways:

**`WEEK030/twoways.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Signed:
  db        "with a sign:     %d", 10, 0                        ; line for the first answer
Text_Unsigned:
  db        "without a sign:  %d", 10, 0                        ; line for the second answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks if -1 is less than 1, with jl and with jb.
;
; @details The answer is 1 for yes and 0 for no.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, -1                                             ; load the first number
.main_Signed:
  mov       r12d, 1                                             ; expect yes
  cmp       ebx, 1                                              ; compare both numbers
  jl        .main_Show_Signed                                   ; branch if less, with a sign
  mov       r12d, 0                                             ; the answer is no
.main_Show_Signed:
  lea       rcx, [Text_Signed]                                  ; load address of the line
  mov       edx, r12d                                           ; load the answer
  call      printf                                              ; show it
.main_Unsigned:
  mov       r12d, 1                                             ; expect yes
  cmp       ebx, 1                                              ; compare both numbers
  jb        .main_Show_Unsigned                                 ; branch if below, without a sign
  mov       r12d, 0                                             ; the answer is no
.main_Show_Unsigned:
  lea       rcx, [Text_Unsigned]                                ; load address of the line
  mov       edx, r12d                                           ; load the answer
  call      printf                                              ; show it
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
> - `call`: goes to a function (chapter 25)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 twoways.asm
PS> gcc twoways.obj -o twoways.exe
PS> .\twoways.exe
with a sign:     1
without a sign:  0
```

> **Stop and predict**
>
> A place in a map is −64. Somebody writes `cmp eax, 0` and then `jb .main_Outside`. Will the jump ever happen, for any number in `eax`?
>
> My answer: \_\_\_\_\_\_\_\_

It never happens. Without a sign there is no number below 0. NASM is silent, because the code is allowed. Mistakes like this one have been found in many famous programs.

### `je and jz`: *jump if equal*

Jumps if ZF is 1: after a `cmp` both numbers were equal. `jz`, *jump if zero*, is the same instruction with another name. People write `jz` after a calculation and `je` after a `cmp`.

**Flags it changes:** none.

**`WEEK030/steps/je.asm`**

```nasm
  mov       eax, 7                                              ; load a number
  cmp       eax, 5                                              ; compare
  je        .main_Skip                                          ; not true, so it goes on
  cmp       eax, 7                                              ; compare with another number
  je        .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 7`    | It puts the number 7 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, 5`    | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `je .main_Skip` | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 33       | `cmp eax, 7`    | It compares the number in `eax` (4 bytes) with the number 7. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `je .main_Skip` | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`   | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Skip:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 37       | `mov ecx, 1`    | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 je
```

| **Step** | **Instruction** | **`rip`**      | **`eax`** | **`ZF`** | **`ecx`** |
| -------- | --------------- | -------------- | --------- | -------- | --------- |
|          | at `main`       | `main`         | `?`       | `?`      | `?`       |
| 1        | `mov eax, 7`    | `main+5`       | `7`       | `?`      | `?`       |
| 2        | `cmp eax, 5`    | `main+8`       | `7`       | `0`      | `?`       |
| 3        | `je .main_Skip` | `main+10`      | `7`       | `0`      | `?`       |
| 4        | `cmp eax, 7`    | `main+13`      | `7`       | `1`      | `?`       |
| 5        | `je .main_Skip` | `.main_Skip`   | `7`       | `1`      | `?`       |
| 6        | `mov ecx, 1`    | `.main_Skip+5` | `7`       | `1`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6285d145d <main+13>:  je     0x7ff6285d1464 <main.main_Skip>
(gdb) info registers eax eflags rip
eax            0x7                 7
eflags         0x246               [ PF ZF IF ]
rip            0x7ff6285d145d      0x7ff6285d145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0x7                 7
eflags         0x246               [ PF ZF IF ]
rip            0x7ff6285d1464      0x7ff6285d1464 <main.main_Skip>
```

**Look:** After step 2 ZF is 0. So step 3 only goes to the next line. After step 4 ZF is 1, and step 5 jumps over the line with the 99.

**In a game:** “Has the player reached the exit?”

### `jne and jnz`: *jump if not equal*

Jumps if ZF is 0: the numbers were different. `jnz` is the same instruction.

**Flags it changes:** none.

**`WEEK030/steps/jne.asm`**

```nasm
  mov       eax, 7                                              ; load a number
  cmp       eax, 7                                              ; compare
  jne       .main_Skip                                          ; not true, so it goes on
  cmp       eax, 5                                              ; compare with another number
  jne       .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 7`     | It puts the number 7 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, 7`     | It compares the number in `eax` (4 bytes) with the number 7. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `jne .main_Skip` | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 33       | `cmp eax, 5`     | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `jne .main_Skip` | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`    | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Skip:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 37       | `mov ecx, 1`     | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 jne
```

| **Step** | **Instruction**  | **`rip`**      | **`eax`** | **`ZF`** | **`ecx`** |
| -------- | ---------------- | -------------- | --------- | -------- | --------- |
|          | at `main`        | `main`         | `?`       | `?`      | `?`       |
| 1        | `mov eax, 7`     | `main+5`       | `7`       | `?`      | `?`       |
| 2        | `cmp eax, 7`     | `main+8`       | `7`       | `1`      | `?`       |
| 3        | `jne .main_Skip` | `main+10`      | `7`       | `1`      | `?`       |
| 4        | `cmp eax, 5`     | `main+13`      | `7`       | `0`      | `?`       |
| 5        | `jne .main_Skip` | `.main_Skip`   | `7`       | `0`      | `?`       |
| 6        | `mov ecx, 1`     | `.main_Skip+5` | `7`       | `0`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff66eb1145d <main+13>:  jne    0x7ff66eb11464 <main.main_Skip>
(gdb) info registers eax eflags rip
eax            0x7                 7
eflags         0x202               [ IF ]
rip            0x7ff66eb1145d      0x7ff66eb1145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0x7                 7
eflags         0x202               [ IF ]
rip            0x7ff66eb11464      0x7ff66eb11464 <main.main_Skip>
```

**Look:** Equal in step 2, so step 3 goes on. Different in step 4, so step 5 jumps.

**In a game:** The end of many loops: “not finished yet, so go back”.

### `jl`: *jump if less*

Jumps if the first number is smaller, **with** a sign. The processor looks if SF and OF are different.

**Flags it changes:** none.

**`WEEK030/steps/jl.asm`**

```nasm
  mov       eax, -3                                             ; load a number
  cmp       eax, -10                                            ; compare
  jl        .main_Skip                                          ; not true, so it goes on
  cmp       eax, 5                                              ; compare with another number
  jl        .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, -3`   | It puts the number -3 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, -10`  | It compares the number in `eax` (4 bytes) with the number -10. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `jl .main_Skip` | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 33       | `cmp eax, 5`    | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `jl .main_Skip` | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`   | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Skip:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 37       | `mov ecx, 1`    | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 jl
```

| **Step** | **Instruction** | **`rip`**      | **`eax`** | **`SF`** | **`OF`** | **`ecx`** |
| -------- | --------------- | -------------- | --------- | -------- | -------- | --------- |
|          | at `main`       | `main`         | `?`       | `?`      | `?`      | `?`       |
| 1        | `mov eax, -3`   | `main+5`       | `-3`      | `?`      | `?`      | `?`       |
| 2        | `cmp eax, -10`  | `main+8`       | `-3`      | `0`      | `0`      | `?`       |
| 3        | `jl .main_Skip` | `main+10`      | `-3`      | `0`      | `0`      | `?`       |
| 4        | `cmp eax, 5`    | `main+13`      | `-3`      | `1`      | `0`      | `?`       |
| 5        | `jl .main_Skip` | `.main_Skip`   | `-3`      | `1`      | `0`      | `?`       |
| 6        | `mov ecx, 1`    | `.main_Skip+5` | `-3`      | `1`      | `0`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6ab36145d <main+13>:  jl     0x7ff6ab361464 <main.main_Skip>
(gdb) info registers eax eflags rip
eax            0xfffffffd          -3
eflags         0x282               [ SF IF ]
rip            0x7ff6ab36145d      0x7ff6ab36145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0xfffffffd          -3
eflags         0x282               [ SF IF ]
rip            0x7ff6ab361464      0x7ff6ab361464 <main.main_Skip>
```

**Look:** −3 is not less than −10. It is less than 5. Look at step 4: SF is 1 and OF is 0. They are different, so `jl` jumps.

**In a game:** “Is x less than 0?” Then the ball has left the screen.

### `jle`: *jump if less or equal*

Jumps if the first number is smaller or equal, with a sign.

**Flags it changes:** none.

**`WEEK030/steps/jle.asm`**

```nasm
  mov       eax, 5                                              ; load a number
  cmp       eax, 4                                              ; compare
  jle       .main_Skip                                          ; not true, so it goes on
  cmp       eax, 5                                              ; compare with another number
  jle       .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 5`     | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, 4`     | It compares the number in `eax` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `jle .main_Skip` | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 33       | `cmp eax, 5`     | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `jle .main_Skip` | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`    | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Skip:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 37       | `mov ecx, 1`     | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 jle
```

| **Step** | **Instruction**  | **`rip`**      | **`eax`** | **`ZF`** | **`SF`** | **`OF`** | **`ecx`** |
| -------- | ---------------- | -------------- | --------- | -------- | -------- | -------- | --------- |
|          | at `main`        | `main`         | `?`       | `?`      | `?`      | `?`      | `?`       |
| 1        | `mov eax, 5`     | `main+5`       | `5`       | `?`      | `?`      | `?`      | `?`       |
| 2        | `cmp eax, 4`     | `main+8`       | `5`       | `0`      | `0`      | `0`      | `?`       |
| 3        | `jle .main_Skip` | `main+10`      | `5`       | `0`      | `0`      | `0`      | `?`       |
| 4        | `cmp eax, 5`     | `main+13`      | `5`       | `1`      | `0`      | `0`      | `?`       |
| 5        | `jle .main_Skip` | `.main_Skip`   | `5`       | `1`      | `0`      | `0`      | `?`       |
| 6        | `mov ecx, 1`     | `.main_Skip+5` | `5`       | `1`      | `0`      | `0`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff76c72145d <main+13>:  jle    0x7ff76c721464 <main.main_Skip>
(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x246               [ PF ZF IF ]
rip            0x7ff76c72145d      0x7ff76c72145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x246               [ PF ZF IF ]
rip            0x7ff76c721464      0x7ff76c721464 <main.main_Skip>
```

**Look:** 5 is not less than 4. But 5 is equal to 5. ZF is 1, and that is enough.

**In a game:** “Is the health 0 or below?”

### `jg`: *jump if greater*

Jumps if the first number is larger, with a sign.

**Flags it changes:** none.

**`WEEK030/steps/jg.asm`**

```nasm
  mov       eax, 5                                              ; load a number
  cmp       eax, 5                                              ; compare
  jg        .main_Skip                                          ; not true, so it goes on
  cmp       eax, -1                                             ; compare with another number
  jg        .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 5`    | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, 5`    | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `jg .main_Skip` | It asks: was the first number greater, with a sign? The flags know it: yes means ZF is 0, and SF and OF are the same. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 33       | `cmp eax, -1`   | It compares the number in `eax` (4 bytes) with the number -1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `jg .main_Skip` | It asks: was the first number greater, with a sign? The flags know it: yes means ZF is 0, and SF and OF are the same. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`   | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Skip:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 37       | `mov ecx, 1`    | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 jg
```

| **Step** | **Instruction** | **`rip`**      | **`eax`** | **`ZF`** | **`SF`** | **`OF`** | **`ecx`** |
| -------- | --------------- | -------------- | --------- | -------- | -------- | -------- | --------- |
|          | at `main`       | `main`         | `?`       | `?`      | `?`      | `?`      | `?`       |
| 1        | `mov eax, 5`    | `main+5`       | `5`       | `?`      | `?`      | `?`      | `?`       |
| 2        | `cmp eax, 5`    | `main+8`       | `5`       | `1`      | `0`      | `0`      | `?`       |
| 3        | `jg .main_Skip` | `main+10`      | `5`       | `1`      | `0`      | `0`      | `?`       |
| 4        | `cmp eax, -1`   | `main+13`      | `5`       | `0`      | `0`      | `0`      | `?`       |
| 5        | `jg .main_Skip` | `.main_Skip`   | `5`       | `0`      | `0`      | `0`      | `?`       |
| 6        | `mov ecx, 1`    | `.main_Skip+5` | `5`       | `0`      | `0`      | `0`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff74ee3145d <main+13>:  jg     0x7ff74ee31464 <main.main_Skip>
(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x217               [ CF PF AF IF ]
rip            0x7ff74ee3145d      0x7ff74ee3145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x217               [ CF PF AF IF ]
rip            0x7ff74ee31464      0x7ff74ee31464 <main.main_Skip>
```

**Look:** 5 is not larger than 5. But it is larger than −1. ZF is 0, and SF and OF are the same.

**In a game:** “More points than the best player?”

### `jge`: *jump if greater or equal*

Jumps if the first number is larger or equal, with a sign. That is so if SF and OF are the same.

**Flags it changes:** none.

**`WEEK030/steps/jge.asm`**

```nasm
  mov       eax, 5                                              ; load a number
  cmp       eax, 6                                              ; compare
  jge       .main_Skip                                          ; not true, so it goes on
  cmp       eax, 5                                              ; compare with another number
  jge       .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 5`     | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, 6`     | It compares the number in `eax` (4 bytes) with the number 6. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `jge .main_Skip` | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 33       | `cmp eax, 5`     | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `jge .main_Skip` | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`    | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Skip:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 37       | `mov ecx, 1`     | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 jge
```

| **Step** | **Instruction**  | **`rip`**      | **`eax`** | **`ZF`** | **`SF`** | **`OF`** | **`ecx`** |
| -------- | ---------------- | -------------- | --------- | -------- | -------- | -------- | --------- |
|          | at `main`        | `main`         | `?`       | `?`      | `?`      | `?`      | `?`       |
| 1        | `mov eax, 5`     | `main+5`       | `5`       | `?`      | `?`      | `?`      | `?`       |
| 2        | `cmp eax, 6`     | `main+8`       | `5`       | `0`      | `1`      | `0`      | `?`       |
| 3        | `jge .main_Skip` | `main+10`      | `5`       | `0`      | `1`      | `0`      | `?`       |
| 4        | `cmp eax, 5`     | `main+13`      | `5`       | `1`      | `0`      | `0`      | `?`       |
| 5        | `jge .main_Skip` | `.main_Skip`   | `5`       | `1`      | `0`      | `0`      | `?`       |
| 6        | `mov ecx, 1`     | `.main_Skip+5` | `5`       | `1`      | `0`      | `0`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff771b8145d <main+13>:  jge    0x7ff771b81464 <main.main_Skip>
(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x246               [ PF ZF IF ]
rip            0x7ff771b8145d      0x7ff771b8145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x246               [ PF ZF IF ]
rip            0x7ff771b81464      0x7ff771b81464 <main.main_Skip>
```

**Look:** 5 is not at least 6. But it is at least 5.

**In a game:** “Enough money for this weapon?”

### `jb`: *jump if below*

Jumps if the first number is smaller, **without** a sign. That is so if CF is 1. `jc`, *jump if carry*, is the same instruction.

**Flags it changes:** none.

**`WEEK030/steps/jb.asm`**

```nasm
  mov       eax, 5                                              ; load a number
  cmp       eax, 3                                              ; compare
  jb        .main_Skip                                          ; not true, so it goes on
  cmp       eax, -1                                             ; compare with another number
  jb        .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 5`    | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, 3`    | It compares the number in `eax` (4 bytes) with the number 3. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `jb .main_Skip` | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 33       | `cmp eax, -1`   | It compares the number in `eax` (4 bytes) with the number -1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `jb .main_Skip` | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`   | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Skip:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 37       | `mov ecx, 1`    | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 jb
```

| **Step** | **Instruction** | **`rip`**      | **`eax`** | **`CF`** | **`ecx`** |
| -------- | --------------- | -------------- | --------- | -------- | --------- |
|          | at `main`       | `main`         | `?`       | `?`      | `?`       |
| 1        | `mov eax, 5`    | `main+5`       | `5`       | `?`      | `?`       |
| 2        | `cmp eax, 3`    | `main+8`       | `5`       | `0`      | `?`       |
| 3        | `jb .main_Skip` | `main+10`      | `5`       | `0`      | `?`       |
| 4        | `cmp eax, -1`   | `main+13`      | `5`       | `1`      | `?`       |
| 5        | `jb .main_Skip` | `.main_Skip`   | `5`       | `1`      | `?`       |
| 6        | `mov ecx, 1`    | `.main_Skip+5` | `5`       | `1`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6970e145d <main+13>:  jb     0x7ff6970e1464 <main.main_Skip>
(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x217               [ CF PF AF IF ]
rip            0x7ff6970e145d      0x7ff6970e145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x217               [ CF PF AF IF ]
rip            0x7ff6970e1464      0x7ff6970e1464 <main.main_Skip>
```

**Look:** 5 is not below 3. In step 4 the −1 surprises many people: without a sign it is 4,294,967,295, the largest number of all. So 5 **is** below it. `jl` would not have jumped here.

**In a game:** Addresses and sizes have no sign.

### `jbe`: *jump if below or equal*

Jumps if the first number is smaller or equal, without a sign: CF is 1 or ZF is 1.

**Flags it changes:** none.

**`WEEK030/steps/jbe.asm`**

```nasm
  mov       eax, 5                                              ; load a number
  cmp       eax, 4                                              ; compare
  jbe       .main_Skip                                          ; not true, so it goes on
  cmp       eax, 5                                              ; compare with another number
  jbe       .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 5`     | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, 4`     | It compares the number in `eax` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `jbe .main_Skip` | It asks: was the first number below or equal, without a sign? The flags know it: yes means CF is 1 or ZF is 1. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 33       | `cmp eax, 5`     | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `jbe .main_Skip` | It asks: was the first number below or equal, without a sign? The flags know it: yes means CF is 1 or ZF is 1. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`    | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Skip:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 37       | `mov ecx, 1`     | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 jbe
```

| **Step** | **Instruction**  | **`rip`**      | **`eax`** | **`CF`** | **`ZF`** | **`ecx`** |
| -------- | ---------------- | -------------- | --------- | -------- | -------- | --------- |
|          | at `main`        | `main`         | `?`       | `?`      | `?`      | `?`       |
| 1        | `mov eax, 5`     | `main+5`       | `5`       | `?`      | `?`      | `?`       |
| 2        | `cmp eax, 4`     | `main+8`       | `5`       | `0`      | `0`      | `?`       |
| 3        | `jbe .main_Skip` | `main+10`      | `5`       | `0`      | `0`      | `?`       |
| 4        | `cmp eax, 5`     | `main+13`      | `5`       | `0`      | `1`      | `?`       |
| 5        | `jbe .main_Skip` | `.main_Skip`   | `5`       | `0`      | `1`      | `?`       |
| 6        | `mov ecx, 1`     | `.main_Skip+5` | `5`       | `0`      | `1`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7ad9a145d <main+13>:  jbe    0x7ff7ad9a1464 <main.main_Skip>
(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x246               [ PF ZF IF ]
rip            0x7ff7ad9a145d      0x7ff7ad9a145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x246               [ PF ZF IF ]
rip            0x7ff7ad9a1464      0x7ff7ad9a1464 <main.main_Skip>
```

**Look:** 5 is not below 4. In step 4 both are equal, and ZF is 1.

**In a game:** “Does it still fit into the memory that I have?”

### `ja`: *jump if above*

Jumps if the first number is larger, without a sign: CF and ZF must both be 0.

**Flags it changes:** none.

**`WEEK030/steps/ja.asm`**

```nasm
  mov       eax, 5                                              ; load a number
  cmp       eax, 5                                              ; compare
  ja        .main_Skip                                          ; not true, so it goes on
  cmp       eax, 3                                              ; compare with another number
  ja        .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 5`    | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, 5`    | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `ja .main_Skip` | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 33       | `cmp eax, 3`    | It compares the number in `eax` (4 bytes) with the number 3. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `ja .main_Skip` | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`   | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Skip:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 37       | `mov ecx, 1`    | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 ja
```

| **Step** | **Instruction** | **`rip`**      | **`eax`** | **`CF`** | **`ZF`** | **`ecx`** |
| -------- | --------------- | -------------- | --------- | -------- | -------- | --------- |
|          | at `main`       | `main`         | `?`       | `?`      | `?`      | `?`       |
| 1        | `mov eax, 5`    | `main+5`       | `5`       | `?`      | `?`      | `?`       |
| 2        | `cmp eax, 5`    | `main+8`       | `5`       | `0`      | `1`      | `?`       |
| 3        | `ja .main_Skip` | `main+10`      | `5`       | `0`      | `1`      | `?`       |
| 4        | `cmp eax, 3`    | `main+13`      | `5`       | `0`      | `0`      | `?`       |
| 5        | `ja .main_Skip` | `.main_Skip`   | `5`       | `0`      | `0`      | `?`       |
| 6        | `mov ecx, 1`    | `.main_Skip+5` | `5`       | `0`      | `0`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6d788145d <main+13>:  ja     0x7ff6d7881464 <main.main_Skip>
(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x202               [ IF ]
rip            0x7ff6d788145d      0x7ff6d788145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x202               [ IF ]
rip            0x7ff6d7881464      0x7ff6d7881464 <main.main_Skip>
```

**Look:** 5 is not above 5. It is above 3, and both flags are 0.

**In a game:** A clever check of two borders: a number below 0 looks huge without a sign, so one `ja` catches both sides.

### `jae and jnc`: *jump if above or equal*

Jumps if the first number is larger or equal, without a sign: CF is 0. `jnc`, *jump if no carry*, is the same instruction.

**Flags it changes:** none.

**`WEEK030/steps/jae.asm`**

```nasm
  mov       eax, 5                                              ; load a number
  cmp       eax, 6                                              ; compare
  jae       .main_Skip                                          ; not true, so it goes on
  cmp       eax, 5                                              ; compare with another number
  jae       .main_Skip                                          ; true, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Skip:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 5`     | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `cmp eax, 6`     | It compares the number in `eax` (4 bytes) with the number 6. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 32       | `jae .main_Skip` | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 33       | `cmp eax, 5`     | It compares the number in `eax` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 34       | `jae .main_Skip` | It asks: was the first number above or equal, without a sign? The flags know it: yes means CF is 0. If yes, the program goes on at `.main_Skip`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`    | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Skip:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Skip`. |
| 37       | `mov ecx, 1`     | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 jae
```

| **Step** | **Instruction**  | **`rip`**      | **`eax`** | **`CF`** | **`ecx`** |
| -------- | ---------------- | -------------- | --------- | -------- | --------- |
|          | at `main`        | `main`         | `?`       | `?`      | `?`       |
| 1        | `mov eax, 5`     | `main+5`       | `5`       | `?`      | `?`       |
| 2        | `cmp eax, 6`     | `main+8`       | `5`       | `1`      | `?`       |
| 3        | `jae .main_Skip` | `main+10`      | `5`       | `1`      | `?`       |
| 4        | `cmp eax, 5`     | `main+13`      | `5`       | `0`      | `?`       |
| 5        | `jae .main_Skip` | `.main_Skip`   | `5`       | `0`      | `?`       |
| 6        | `mov ecx, 1`     | `.main_Skip+5` | `5`       | `0`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff645ca145d <main+13>:  jae    0x7ff645ca1464 <main.main_Skip>
(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x246               [ PF ZF IF ]
rip            0x7ff645ca145d      0x7ff645ca145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0x5                 5
eflags         0x246               [ PF ZF IF ]
rip            0x7ff645ca1464      0x7ff645ca1464 <main.main_Skip>
```

**Look:** In step 2 the machine had to borrow for 5 − 6, so CF is 1. In step 4 it did not.

**In a game:** “Is this number outside the table?” Then stop, before it reads foreign memory.

### `js`: *jump if sign*

Jumps if SF is 1: the last result was below zero.

**Flags it changes:** none.

**`WEEK030/steps/js.asm`**

```nasm
  mov       eax, 5                                              ; load the health
  sub       eax, 3                                              ; a small hit
  js        .main_Dead                                          ; not below 0, so it goes on
  sub       eax, 9                                              ; a hard hit
  js        .main_Dead                                          ; below 0, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Dead:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 5`    | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `sub eax, 3`    | It subtracts the number 3 from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `js .main_Dead` | It asks: was the result below 0? The flags know it: yes means SF is 1. If yes, the program goes on at `.main_Dead`. If no, it simply goes on with the next line. |
| 33       | `sub eax, 9`    | It subtracts the number 9 from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `js .main_Dead` | It asks: was the result below 0? The flags know it: yes means SF is 1. If yes, the program goes on at `.main_Dead`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`   | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Dead:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Dead`. |
| 37       | `mov ecx, 1`    | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 js
```

| **Step** | **Instruction** | **`rip`**      | **`eax`** | **`SF`** | **`ecx`** |
| -------- | --------------- | -------------- | --------- | -------- | --------- |
|          | at `main`       | `main`         | `?`       | `?`      | `?`       |
| 1        | `mov eax, 5`    | `main+5`       | `5`       | `?`      | `?`       |
| 2        | `sub eax, 3`    | `main+8`       | `2`       | `0`      | `?`       |
| 3        | `js .main_Dead` | `main+10`      | `2`       | `0`      | `?`       |
| 4        | `sub eax, 9`    | `main+13`      | `-7`      | `1`      | `?`       |
| 5        | `js .main_Dead` | `.main_Dead`   | `-7`      | `1`      | `?`       |
| 6        | `mov ecx, 1`    | `.main_Dead+5` | `-7`      | `1`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6e03e145d <main+13>:  js     0x7ff6e03e1464 <main.main_Dead>
(gdb) info registers eax eflags rip
eax            0xfffffff9          -7
eflags         0x297               [ CF PF AF SF IF ]
rip            0x7ff6e03e145d      0x7ff6e03e145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0xfffffff9          -7
eflags         0x297               [ CF PF AF SF IF ]
rip            0x7ff6e03e1464      0x7ff6e03e1464 <main.main_Dead>
```

**Look:** You need no `cmp`. The `sub` has already set the flag. 2 is not below zero, −7 is.

**In a game:** Subtract the damage and jump at once.

### `jns`: *jump if not sign*

Jumps if SF is 0: the last result was zero or above.

**Flags it changes:** none.

**`WEEK030/steps/jns.asm`**

```nasm
  mov       eax, 1                                              ; load a counter
  sub       eax, 2                                              ; now it is below 0
  jns       .main_Alive                                         ; below 0, so it goes on
  add       eax, 5                                              ; now it is above 0
  jns       .main_Alive                                         ; not below 0, so it jumps
  mov       ecx, 99                                             ; this line never runs
.main_Alive:
  mov       ecx, 1                                              ; go on here
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**          | **What it does**                                             |
| -------- | ----------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 1`      | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `sub eax, 2`      | It subtracts the number 2 from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `jns .main_Alive` | It asks: was the result 0 or more? The flags know it: yes means SF is 0. If yes, the program goes on at `.main_Alive`. If no, it simply goes on with the next line. |
| 33       | `add eax, 5`      | It adds the number 5 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `jns .main_Alive` | It asks: was the result 0 or more? The flags know it: yes means SF is 0. If yes, the program goes on at `.main_Alive`. If no, it simply goes on with the next line. |
| 35       | `mov ecx, 99`     | It puts the number 99 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 36       | `.main_Alive:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Alive`. |
| 37       | `mov ecx, 1`      | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 38       | `ret`             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 30 jns
```

| **Step** | **Instruction**   | **`rip`**       | **`eax`** | **`SF`** | **`ecx`** |
| -------- | ----------------- | --------------- | --------- | -------- | --------- |
|          | at `main`         | `main`          | `?`       | `?`      | `?`       |
| 1        | `mov eax, 1`      | `main+5`        | `1`       | `?`      | `?`       |
| 2        | `sub eax, 2`      | `main+8`        | `-1`      | `1`      | `?`       |
| 3        | `jns .main_Alive` | `main+10`       | `-1`      | `1`      | `?`       |
| 4        | `add eax, 5`      | `main+13`       | `4`       | `0`      | `?`       |
| 5        | `jns .main_Alive` | `.main_Alive`   | `4`       | `0`      | `?`       |
| 6        | `mov ecx, 1`      | `.main_Alive+5` | `4`       | `0`      | `1`       |

Step 5 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7274a145d <main+13>:  jns    0x7ff7274a1464 <main.main_Alive>
(gdb) info registers eax eflags rip
eax            0x4                 4
eflags         0x213               [ CF AF IF ]
rip            0x7ff7274a145d      0x7ff7274a145d <main+13>
(gdb) stepi

(gdb) info registers eax eflags rip
eax            0x4                 4
eflags         0x213               [ CF AF IF ]
rip            0x7ff7274a1464      0x7ff7274a1464 <main.main_Alive>
```

**Look:** −1 in step 2, 4 in step 4.

**In a game:** A loop that counts down to 0 **and** still wants to do the round with 0.

---

## Part 4: The Programs of This Week

All programs of this chapter lie in the folder `WEEK030`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK030
```

| Program | What it does |
| --- | --- |
| [between.asm](between.asm) | Solution: is a number between 10 and 20? *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [door.asm](door.asm) | A door that asks three questions. |
| [fall.asm](fall.asm) | Exercise: this program has a mistake. Find it. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [health.asm](health.asm) | Chooses one of three messages. |
| [largest.asm](largest.asm) | Solution: finds the largest of three numbers. *(solution of an exercise)* |
| [leap.asm](leap.asm) | Solution: has a year 366 days? *(solution of an exercise)* |
| [nojump.asm](nojump.asm) | Chooses the larger number without a jump. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [path.asm](path.asm) | Exercise: follow the path through this program. *(solution of an exercise)* |
| [screen.asm](screen.asm) | Solution: keeps the player on the screen. *(solution of an exercise)* |
| [shield.asm](shield.asm) | Subtracts damage, but never goes below 0. |
| [twoways.asm](twoways.asm) | Compares the same bits in two ways. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 between.asm
PS> gcc between.obj -o between.exe
PS> .\between.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK030a.md](WEEK030a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [22-jumps.pdf](../textbook/steps/22-jumps.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `cmp` subtracts and keeps only the flags.
2. A conditional jump reads the flags.
3. `jl` and `jg` are for numbers with a sign.
4. `jb` and `ja` are for numbers without a sign.

---

## Additional Resources

- [Slides of this week](WEEK030-SLIDES.pdf)
- [Every step in GDB](WEEK030a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/22-jumps.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 29](../WEEK029/WEEK029.md) | [All weeks](../README.md#syllabus) | [Week 31](../WEEK031/WEEK031.md)
