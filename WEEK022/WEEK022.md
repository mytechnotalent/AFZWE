# Week 22: Flags: Who Changes Them and How to Read Them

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

- Name the four most important flags
- Say how each one is made from the gates
- Say which flags an addition or a subtraction sets
- Explain the difference between carry and overflow

This week belongs to **Chapter 17: Flags: what the processor remembers about a result** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 21

Last week was about *Flags: ZF, SF, CF and OF and How They Are Made*. You should be able to explain these sentences in your own words:

- ZF is 1 if the result is 0
- SF is a copy of the highest bit
- CF says that an unsigned result did not fit
- OF says that a signed result did not fit

---

## Part 1: Subtracting

After `sub` the flags work the same way. Only CF has another meaning. It is 1 if you had to **borrow**, which means that the second number was larger than the first one, both without a sign.

| **Calculation** | **Result** | **CF** | **ZF** | **This tells you**       |
| --------------- | ---------- | ------ | ------ | ------------------------ |
| 5 − 3           | 2          | 0      | 0      | the first one is larger  |
| 5 − 5           | 0          | 0      | 1      | both are equal           |
| 3 − 5           | −2         | 1      | 0      | the first one is smaller |

Look at the last column. **A subtraction compares two numbers.** The two flags CF and ZF tell you which one is larger. That is so useful that there is an instruction which subtracts, sets the flags and throws the result away: `cmp`. It changes no register. It is the first half of every “if”, and you will learn the second half in chapter 22.

---

## Part 2: Who changes the flags?

| **Instruction**                               | **What it does with the flags**                   |
| --------------------------------------------- | ------------------------------------------------- |
| `add`, `sub`, `cmp`, `neg`                    | sets all four                                     |
| `and`, `or`, `xor`, `test`                    | sets ZF and SF. CF and OF become 0                |
| `inc`, `dec`                                  | sets ZF, SF and OF, but **leaves CF alone**       |
| `mov`, `movzx`, `movsx`, `lea`, `push`, `pop` | changes no flag                                   |
| `mul`, `div`                                  | some flags are left with values that mean nothing |

A flag keeps its value until another instruction changes it. So you can put a `mov` between a `cmp` and the jump that looks at the flags. But an `add` in between destroys the answer.

> **Watch out**
>
> In chapter 14 you learned that `xor eax, eax` is a short way to write 0. It sets the flags! If you need the flags of an earlier instruction, use `mov eax, 0` there.

### add, now with flags: *add and its flags*

You know this instruction. Now look at the four flags on the right.

**Flags it changes:** CF, ZF, SF and OF.

**`WEEK022/steps/add-flags.asm`**

```nasm
  mov       al, 200                                             ; load a byte
  add       al, 100                                             ; 300 does not fit
  mov       al, 100                                             ; load another one
  add       al, 100                                             ; 200 does not fit with a sign
  mov       al, 255                                             ; the largest byte
  add       al, 1                                               ; the result is 0
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov al, 200`  | It puts the number 200 into `al`. The old number in `al` is gone. No flag changes. |
| 31       | `add al, 100`  | It adds the number 100 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `mov al, 100`  | It puts the number 100 into `al`. The old number in `al` is gone. No flag changes. |
| 33       | `add al, 100`  | It adds the number 100 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `mov al, 255`  | It puts the number 255 into `al`. The old number in `al` is gone. No flag changes. |
| 35       | `add al, 1`    | It adds the number 1 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 36       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 22 add-flags
```

| **Step** | **Instruction** | **`al`** | **`al`** | **`CF`** | **`ZF`** | **`SF`** | **`OF`** |
| -------- | --------------- | -------- | -------- | -------- | -------- | -------- | -------- |
|          | at `main`       | `?`      | `?`      | `?`      | `?`      | `?`      | `?`      |
| 1        | `mov al, 200`   | `200`    | `-56`    | `?`      | `?`      | `?`      | `?`      |
| 2        | `add al, 100`   | `44`     | `44`     | `1`      | `0`      | `0`      | `0`      |
| 3        | `mov al, 100`   | `100`    | `100`    | `1`      | `0`      | `0`      | `0`      |
| 4        | `add al, 100`   | `200`    | `-56`    | `0`      | `0`      | `1`      | `1`      |
| 5        | `mov al, 255`   | `255`    | `-1`     | `0`      | `0`      | `1`      | `1`      |
| 6        | `add al, 1`     | `0`      | `0`      | `1`      | `1`      | `0`      | `0`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7dcdf1452 <main+2>:  add    al,0x64
(gdb) info registers al eflags
al             0xc8                -56
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers al eflags
al             0x2c                44
eflags         0x203               [ CF IF ]
```

**Look:** Step 2 is 44, because 300 − 256 = 44. CF is 1. In step 4 the result 200 is right without a sign, so CF is 0. But with a sign it is −56, so OF is 1. In step 6 the byte is 0: ZF is 1, and CF as well. And in steps 3 and 5 you see that `mov` changes no flag. `gdb` only writes the names of the flags that are 1. AF, IF and RF are nothing for us. You can ignore them.

**In a game:** Health above 255 in a byte would start again at 0. CF tells you.

### sub, now with flags: *sub and its flags*

A subtraction, three times: the second number is smaller, equal and larger.

**Flags it changes:** CF, ZF, SF and OF.

**`WEEK022/steps/sub-flags.asm`**

```nasm
  mov       eax, 5                                              ; load the first number
  sub       eax, 3                                              ; the second one is smaller
  mov       eax, 5                                              ; load it again
  sub       eax, 5                                              ; both are equal
  mov       eax, 5                                              ; load it again
  sub       eax, 7                                              ; the second one is larger
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 5`   | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `sub eax, 3`   | It subtracts the number 3 from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `mov eax, 5`   | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 33       | `sub eax, 5`   | It subtracts the number 5 from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `mov eax, 5`   | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 35       | `sub eax, 7`   | It subtracts the number 7 from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 36       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 22 sub-flags
```

| **Step** | **Instruction** | **`eax`** | **`CF`** | **`ZF`** | **`SF`** | **`OF`** |
| -------- | --------------- | --------- | -------- | -------- | -------- | -------- |
|          | at `main`       | `?`       | `?`      | `?`      | `?`      | `?`      |
| 1        | `mov eax, 5`    | `5`       | `?`      | `?`      | `?`      | `?`      |
| 2        | `sub eax, 3`    | `2`       | `0`      | `0`      | `0`      | `0`      |
| 3        | `mov eax, 5`    | `5`       | `0`      | `0`      | `0`      | `0`      |
| 4        | `sub eax, 5`    | `0`       | `0`      | `1`      | `0`      | `0`      |
| 5        | `mov eax, 5`    | `5`       | `0`      | `1`      | `0`      | `0`      |
| 6        | `sub eax, 7`    | `-2`      | `1`      | `0`      | `1`      | `0`      |

Step 6 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7d2091465 <main+21>:  sub    eax,0x7
(gdb) info registers eax eflags
eax            0x5                 5
eflags         0x246               [ PF ZF IF ]
(gdb) stepi

(gdb) info registers eax eflags
eax            0xfffffffe          -2
eflags         0x293               [ CF AF SF IF ]
```

**Look:** Smaller: no flag is on. Equal: ZF is 1. Larger: CF is 1, because the machine had to borrow, and SF is 1, because the result is below zero.

**In a game:** “Is the health used up?” is a subtraction and a look at the flags.

### inc, now with flags: *inc leaves CF alone*

`inc` and `dec` set ZF, SF and OF, but they never touch CF.

**Flags it changes:** ZF, SF and OF. CF stays as it was.

**`WEEK022/steps/inc-flags.asm`**

```nasm
  mov       al, 255                                             ; the largest byte
  add       al, 1                                               ; it wraps to 0
  mov       al, 255                                             ; load it again
  inc       al                                                  ; it wraps again
  mov       al, 5                                               ; load a small number
  add       al, 1                                               ; now nothing is carried
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov al, 255`  | It puts the number 255 into `al`. The old number in `al` is gone. No flag changes. |
| 31       | `add al, 1`    | It adds the number 1 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `mov al, 255`  | It puts the number 255 into `al`. The old number in `al` is gone. No flag changes. |
| 33       | `inc al`       | It adds 1 to `al` (1 byte). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 34       | `mov al, 5`    | It puts the number 5 into `al`. The old number in `al` is gone. No flag changes. |
| 35       | `add al, 1`    | It adds the number 1 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 36       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 22 inc-flags
```

| **Step** | **Instruction** | **`al`** | **`CF`** | **`ZF`** |
| -------- | --------------- | -------- | -------- | -------- |
|          | at `main`       | `?`      | `?`      | `?`      |
| 1        | `mov al, 255`   | `255`    | `?`      | `?`      |
| 2        | `add al, 1`     | `0`      | `1`      | `1`      |
| 3        | `mov al, 255`   | `255`    | `1`      | `1`      |
| 4        | `inc al`        | `0`      | `1`      | `1`      |
| 5        | `mov al, 5`     | `5`      | `1`      | `1`      |
| 6        | `add al, 1`     | `6`      | `0`      | `0`      |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff6f6b01456 <main+6>:  inc    al
(gdb) info registers al eflags
al             0xff                -1
eflags         0x257               [ CF PF AF ZF IF ]
(gdb) stepi

(gdb) info registers al eflags
al             0x0                 0
eflags         0x257               [ CF PF AF ZF IF ]
```

**Look:** Step 2 sets CF. In step 4 `inc` wraps around too, and CF is still 1. But that is the **old** 1 from step 2! You can see it if you swap the lines. Only the `add` in step 6 writes CF again.

**In a game:** If you want to know about the carry, use `add`, not `inc`.

---

## Part 3: Reading a flag

Usually you don’t read flags, you jump because of them. But there is a family of instructions that turns a flag into a number:

| **Instruction** | **Makes the byte 1 if** | **Instruction** | **Makes the byte 1 if** |
| --------------- | ----------------------- | --------------- | ----------------------- |
| `setc al`       | CF is 1                 | `setnc al`      | CF is 0                 |
| `setz al`       | ZF is 1                 | `setnz al`      | ZF is 0                 |
| `sets al`       | SF is 1                 | `setns al`      | SF is 0                 |
| `seto al`       | OF is 1                 | `setno al`      | OF is 0                 |

They only write one byte. So the rest of the register keeps its old bits, as you know from chapter 13.

> **Look deeper**
>
> The carry flag has another use. With it you can add numbers that are larger than any register. `adc` adds two numbers **and** the carry flag. First add the lower parts with `add`, then the upper parts with `adc`. The carry moves from one register to the next, just as it moves from one full adder to the next. In this way a program can calculate with thousands of digits.

### `adc`: *add with carry*

Adds the second operand **and** the carry flag.

**Flags it changes:** CF, ZF, SF and OF.

**`WEEK022/steps/adc.asm`**

```nasm
  mov       eax, -1                                             ; lower half: all bits are 1
  mov       edx, 0                                              ; upper half
  add       eax, 1                                              ; the lower half wraps
  adc       edx, 0                                              ; the carry goes into the upper half
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, -1`  | It puts the number -1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov edx, 0`   | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 32       | `add eax, 1`   | It adds the number 1 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 33       | `adc edx, 0`   | It adds the number 0 and also the carry flag CF to `edx`. That is how the carry of the lower half reaches the upper half. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 22 adc
```

| **Step** | **Instruction** | **`edx`** | **`eax`** | **`CF`** |
| -------- | --------------- | --------- | --------- | -------- |
|          | at `main`       | `?`       | `?`       | `?`      |
| 1        | `mov eax, -1`   | `?`       | `-1`      | `?`      |
| 2        | `mov edx, 0`    | `0`       | `-1`      | `?`      |
| 3        | `add eax, 1`    | `0`       | `0`       | `1`      |
| 4        | `adc edx, 0`    | `1`       | `0`       | `0`      |

Step 4 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff64a12145d <main+13>:  adc    edx,0x0
(gdb) info registers edx eax eflags
edx            0x0                 0
eax            0x0                 0
eflags         0x257               [ CF PF AF ZF IF ]
(gdb) stepi

(gdb) info registers edx eax eflags
edx            0x1                 1
eax            0x0                 0
eflags         0x202               [ IF ]
```

**Look:** The lower half becomes 0, and the 1 that fell out is in CF. Step 4 adds 0 + CF, so `edx` becomes 1. Nothing is lost.

**In a game:** Rare today, because 64 bits are enough for nearly everything. Then it is used for secret codes with very long numbers.

### `setz and sete`: *set if zero*

Writes 1 into a byte if ZF is 1, else 0. `sete` is another name for the same instruction.

**Flags it changes:** none.

**`WEEK022/steps/setz.asm`**

```nasm
  mov       ecx, 5                                              ; load a number
  sub       ecx, 5                                              ; the result is 0
  setz      al                                                  ; write 1 if it is 0
  sub       ecx, 1                                              ; the result is not 0
  setz      dl                                                  ; write 1 if it is 0
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov ecx, 5`   | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 31       | `sub ecx, 5`   | It subtracts the number 5 from `ecx` (4 bytes). The difference stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `setz al`      | It writes 1 into `al` if the result was 0 (ZF is 1), and 0 if not. No flag changes. |
| 33       | `sub ecx, 1`   | It subtracts the number 1 from `ecx` (4 bytes). The difference stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `setz dl`      | It writes 1 into `dl` if the result was 0 (ZF is 1), and 0 if not. No flag changes. |
| 35       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 22 setz
```

| **Step** | **Instruction** | **`ecx`** | **`ZF`** | **`al`** | **`dl`** |
| -------- | --------------- | --------- | -------- | -------- | -------- |
|          | at `main`       | `?`       | `?`      | `?`      | `?`      |
| 1        | `mov ecx, 5`    | `5`       | `?`      | `?`      | `?`      |
| 2        | `sub ecx, 5`    | `0`       | `1`      | `?`      | `?`      |
| 3        | `setz al`       | `0`       | `1`      | `1`      | `?`      |
| 4        | `sub ecx, 1`    | `-1`      | `0`      | `1`      | `?`      |
| 5        | `setz dl`       | `-1`      | `0`      | `1`      | `0`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff710841458 <main+8>:  sete   al
(gdb) info registers ecx al eflags
ecx            0x0                 0
al             0x70                112
eflags         0x246               [ PF ZF IF ]
(gdb) stepi

(gdb) info registers ecx al eflags
ecx            0x0                 0
al             0x1                 1
eflags         0x246               [ PF ZF IF ]
```

**Look:** After step 2 ZF is 1, so `al` becomes 1. After step 4 ZF is 0, so `dl` becomes 0. The flag is now a number that you can store.

**In a game:** “Is this enemy dead?” as a number, 1 or 0.

### `setnz and setne`: *set if not zero*

The opposite: writes 1 if ZF is 0. `setne` is another name for it.

**Flags it changes:** none.

**`WEEK022/steps/setnz.asm`**

```nasm
  mov       ecx, 5                                              ; load a number
  sub       ecx, 5                                              ; the result is 0
  setnz     al                                                  ; write 1 if it is not 0
  sub       ecx, 1                                              ; the result is not 0
  setnz     dl                                                  ; write 1 if it is not 0
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov ecx, 5`   | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 31       | `sub ecx, 5`   | It subtracts the number 5 from `ecx` (4 bytes). The difference stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `setnz al`     | It writes 1 into `al` if the result was not 0 (ZF is 0), and 0 if not. No flag changes. |
| 33       | `sub ecx, 1`   | It subtracts the number 1 from `ecx` (4 bytes). The difference stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `setnz dl`     | It writes 1 into `dl` if the result was not 0 (ZF is 0), and 0 if not. No flag changes. |
| 35       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 22 setnz
```

| **Step** | **Instruction** | **`ecx`** | **`ZF`** | **`al`** | **`dl`** |
| -------- | --------------- | --------- | -------- | -------- | -------- |
|          | at `main`       | `?`       | `?`      | `?`      | `?`      |
| 1        | `mov ecx, 5`    | `5`       | `?`      | `?`      | `?`      |
| 2        | `sub ecx, 5`    | `0`       | `1`      | `?`      | `?`      |
| 3        | `setnz al`      | `0`       | `1`      | `0`      | `?`      |
| 4        | `sub ecx, 1`    | `-1`      | `0`      | `0`      | `?`      |
| 5        | `setnz dl`      | `-1`      | `0`      | `0`      | `1`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7ae7a1458 <main+8>:  setne  al
(gdb) info registers ecx al eflags
ecx            0x0                 0
al             0x70                112
eflags         0x246               [ PF ZF IF ]
(gdb) stepi

(gdb) info registers ecx al eflags
ecx            0x0                 0
al             0x0                 0
eflags         0x246               [ PF ZF IF ]
```

**Look:** Compare the table with the last one. `al` and `dl` are swapped.

**In a game:** “Is there still something left?”

### `setc`: *set if carry*

Writes 1 if CF is 1, else 0. `setb` is the same instruction. `setnc` is the opposite.

**Flags it changes:** none.

**`WEEK022/steps/setc.asm`**

```nasm
  mov       al, 200                                             ; load a byte
  add       al, 100                                             ; it does not fit
  setc      cl                                                  ; write 1 if it did not fit
  add       al, 1                                               ; this one fits
  setc      dl                                                  ; write 1 if it did not fit
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov al, 200`  | It puts the number 200 into `al`. The old number in `al` is gone. No flag changes. |
| 31       | `add al, 100`  | It adds the number 100 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `setc cl`      | It writes 1 into `cl` if there was a carry (CF is 1), and 0 if not. No flag changes. |
| 33       | `add al, 1`    | It adds the number 1 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `setc dl`      | It writes 1 into `dl` if there was a carry (CF is 1), and 0 if not. No flag changes. |
| 35       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 22 setc
```

| **Step** | **Instruction** | **`al`** | **`CF`** | **`cl`** | **`dl`** |
| -------- | --------------- | -------- | -------- | -------- | -------- |
|          | at `main`       | `?`      | `?`      | `?`      | `?`      |
| 1        | `mov al, 200`   | `200`    | `?`      | `?`      | `?`      |
| 2        | `add al, 100`   | `44`     | `1`      | `?`      | `?`      |
| 3        | `setc cl`       | `44`     | `1`      | `1`      | `?`      |
| 4        | `add al, 1`     | `45`     | `0`      | `1`      | `?`      |
| 5        | `setc dl`       | `45`     | `0`      | `1`      | `0`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7dad01454 <main+4>:  setb   cl
(gdb) info registers al cl eflags
al             0x2c                44
cl             0x1                 1
eflags         0x203               [ CF IF ]
(gdb) stepi

(gdb) info registers al cl eflags
al             0x2c                44
cl             0x1                 1
eflags         0x203               [ CF IF ]
```

**Look:** The sum in step 2 is 300. `al` keeps only 44, but `cl` remembers that something is missing.

**In a game:** Points that would run over: with the answer in a byte you can keep the highest value.

### `sets`: *set if sign*

Writes 1 if SF is 1, so if the result is below zero. `setns` is the opposite.

**Flags it changes:** none.

**`WEEK022/steps/sets.asm`**

```nasm
  mov       ecx, 3                                              ; load the health
  sub       ecx, 10                                             ; a hard hit
  sets      al                                                  ; write 1 if it is below 0
  add       ecx, 50                                             ; a medicine
  sets      dl                                                  ; write 1 if it is below 0
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov ecx, 3`   | It puts the number 3 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 31       | `sub ecx, 10`  | It subtracts the number 10 from `ecx` (4 bytes). The difference stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `sets al`      | It writes 1 into `al` if the result was below 0 (SF is 1), and 0 if not. No flag changes. |
| 33       | `add ecx, 50`  | It adds the number 50 to `ecx` (4 bytes). The sum stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `sets dl`      | It writes 1 into `dl` if the result was below 0 (SF is 1), and 0 if not. No flag changes. |
| 35       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 22 sets
```

| **Step** | **Instruction** | **`ecx`** | **`SF`** | **`al`** | **`dl`** |
| -------- | --------------- | --------- | -------- | -------- | -------- |
|          | at `main`       | `?`       | `?`      | `?`      | `?`      |
| 1        | `mov ecx, 3`    | `3`       | `?`      | `?`      | `?`      |
| 2        | `sub ecx, 10`   | `-7`      | `1`      | `?`      | `?`      |
| 3        | `sets al`       | `-7`      | `1`      | `1`      | `?`      |
| 4        | `add ecx, 50`   | `43`      | `0`      | `1`      | `?`      |
| 5        | `sets dl`       | `43`      | `0`      | `1`      | `0`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7bbd51458 <main+8>:  sets   al
(gdb) info registers ecx al eflags
ecx            0xfffffff9          -7
al             0x70                112
eflags         0x297               [ CF PF AF SF IF ]
(gdb) stepi

(gdb) info registers ecx al eflags
ecx            0xfffffff9          -7
al             0x1                 1
eflags         0x297               [ CF PF AF SF IF ]
```

**Look:** 3 − 10 is −7. The highest bit is 1, SF copies it, and `sets` makes a number out of it.

**In a game:** “Is the health below zero?”

### `seto`: *set if overflow*

Writes 1 if OF is 1, so if the result did not fit into a number with a sign. `setno` is the opposite.

**Flags it changes:** none.

**`WEEK022/steps/seto.asm`**

```nasm
  mov       al, 100                                             ; load a byte
  add       al, 100                                             ; too large with a sign
  seto      cl                                                  ; write 1 if it did not fit
  mov       al, 100                                             ; load it again
  add       al, 20                                              ; this one fits
  seto      dl                                                  ; write 1 if it did not fit
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov al, 100`  | It puts the number 100 into `al`. The old number in `al` is gone. No flag changes. |
| 31       | `add al, 100`  | It adds the number 100 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 32       | `seto cl`      | It writes 1 into `cl` if the result did not fit with a sign (OF is 1), and 0 if not. No flag changes. |
| 33       | `mov al, 100`  | It puts the number 100 into `al`. The old number in `al` is gone. No flag changes. |
| 34       | `add al, 20`   | It adds the number 20 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 35       | `seto dl`      | It writes 1 into `dl` if the result did not fit with a sign (OF is 1), and 0 if not. No flag changes. |
| 36       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 22 seto
```

| **Step** | **Instruction** | **`al`** | **`OF`** | **`cl`** | **`dl`** |
| -------- | --------------- | -------- | -------- | -------- | -------- |
|          | at `main`       | `?`      | `?`      | `?`      | `?`      |
| 1        | `mov al, 100`   | `100`    | `?`      | `?`      | `?`      |
| 2        | `add al, 100`   | `-56`    | `1`      | `?`      | `?`      |
| 3        | `seto cl`       | `-56`    | `1`      | `1`      | `?`      |
| 4        | `mov al, 100`   | `100`    | `1`      | `1`      | `?`      |
| 5        | `add al, 20`    | `120`    | `0`      | `1`      | `?`      |
| 6        | `seto dl`       | `120`    | `0`      | `1`      | `0`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff661e11454 <main+4>:  seto   cl
(gdb) info registers al cl eflags
al             0xc8                -56
cl             0x1                 1
eflags         0xa82               [ SF IF OF ]
(gdb) stepi

(gdb) info registers al cl eflags
al             0xc8                -56
cl             0x1                 1
eflags         0xa82               [ SF IF OF ]
```

**Look:** 100 + 100 becomes −56. Two numbers above zero gave one below zero, and OF says so.

**In a game:** You rarely need it, because 32 bits are enough for the numbers of a game.

---

## Part 4: The code of this lesson

**`WEEK022/flags.asm`**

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

In `.main_Add` four instructions follow directly after the `add`. They must stand there, because `printf` and most other instructions would change the flags. The set instructions themselves don’t change them.

> **Try it**
>
> 1. Add your own pairs. Don’t forget to change `PAIRS`. Find a pair for which only OF is 1. Can you find one?
> 2. Change `add al` to `sub al`. The line still shows a plus, so change it too. What does CF mean now?

---

## Part 5: Common mistakes

- **“CF is for large numbers and OF for small ones.”** CF is for numbers without a sign, OF for numbers with a sign.
- **Looking at a flag too late.** Something in between may have changed it.
- **“ZF is 1, so the result is 1.”** It is the other way around. ZF = 1 means that the result is 0.

See every line of the programs of this chapter at work in [WEEK022a.md](WEEK022a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Predict the flags

All numbers are bytes. Be careful with the last one.

| **Calculation** | **CF** | **ZF** | **SF** | **OF** |
| --------------- | ------ | ------ | ------ | ------ |
| 255 + 1         |        |        |        |        |
| 64 + 64         |        |        |        |        |
| 10 − 10         |        |        |        |        |
| 5 − 10          |        |        |        |        |
| 128 − 1         |        |        |        |        |

### 2. Which flag knows it?

| **Question after `cmp a, b`**             | **Flag** |
| ----------------------------------------- | -------- |
| Are a and b equal?                        |          |
| Is a smaller than b, both without a sign? |          |
| Did the result not fit, seen with a sign? |          |
| Is the highest bit of the result 1?       |          |

### 3. Put the lines in order

The program gives 1 if 5 is smaller than 9. One line must not stand where many people would put it.

```nasm
[  ]  setc      al
[  ]  cmp       ecx, 9
[  ]  xor       eax, eax
[  ]  mov       ecx, 5
```

### 4. Fill the gaps

The program gives 1 if `ecx` is 7.

```nasm
mov       ecx, 7                    ; load the number
xor       eax, eax                  ; clear the answer
_____       ecx, 7                  ; compare it with 7
_____      _____                    ; 1 if both are equal
ret                                 ; return to Windows
```

### 5. Be the repair shop

255 + 1 does not fit into a byte, so the program should give 1. It gives 0.

**`WEEK022/broken.asm`**

```nasm
  mov       cl, 255                                             ; load the largest byte
  xor       eax, eax                                            ; clear the answer
  inc       cl                                                  ; add 1
  setc      al                                                  ; 1 if it did not fit
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `xor`: turns bits around, or makes a register 0 (chapter 21)

Look at the table *Who changes the flags?* in this chapter.

### 6. Check an answer

Write `answer.asm`. It adds 19 and 23, compares the sum with 42, and gives 1 for yes and 0 for no. Change one of the numbers and look if it finds the mistake.

### 7. For the game

Three enemies have 0, 5 and 0 health. Write `defeated.asm`. It counts how many of them have no health left. You can’t jump yet, but you don’t need to: each comparison gives you a 0 or a 1, and numbers can be added.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. Which flag says that two numbers were equal after `sub`?
2. 127 + 1 in a byte: what are CF, ZF, SF and OF?
3. Which gate makes OF, and what are its inputs?
4. What is the difference between `sub` and `cmp`?
5. Does `mov` change the flags?
6. Why does the processor set flags that you don’t need?
7. *Chapter 16:* Which number is the byte `FF`, with and without a sign?
8. *Chapter 6:* What is a carry?
9. *Chapter 13:* What must you do before you use `eax` after `setz al`?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK022`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK022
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

Go to [WEEK022a.md](WEEK022a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [17-flags.pdf](../textbook/steps/17-flags.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A subtraction sets CF if it had to borrow.
2. `mov` and `lea` never change a flag.
3. `inc` and `dec` `leave` CF alone.
4. Read a flag before the next instruction changes it.

---

## Glossary

|                       |                                                 |
| --------------------- | ----------------------------------------------- |
| **carry flag, CF**    | 1 if a result did not fit, seen without a sign. |
| **zero flag, ZF**     | 1 if a result was 0.                            |
| **sign flag, SF**     | A copy of the highest bit of a result.          |
| **overflow flag, OF** | 1 if a result did not fit, seen with a sign.    |
| **`cmp`**             | Subtracts and keeps only the flags.             |

---

## Additional Resources

- [Slides of this week](WEEK022-SLIDES.pdf)
- [Every step in GDB](WEEK022a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/17-flags.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 21](../WEEK021/WEEK021.md) | [All weeks](../README.md#syllabus) | [Week 23](../WEEK023/WEEK023.md)
