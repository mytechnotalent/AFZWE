# Week 20: Numbers Below Zero: Two's Complement, movsx and movzx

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

- Explain how a computer stores numbers below zero
- Turn a number into its negative on paper
- Say which numbers fit into 8, 16, 32 and 64 bits with a sign
- Use `neg`, `movsx` and `movzx`

This week belongs to **Chapter 16: Numbers below zero** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 19

Last week was about *Adding and Subtracting: add, sub, inc, dec and neg*. You should be able to explain these sentences in your own words:

- add puts the sum into the first operand
- sub takes the second operand away from the first
- `inc` and `dec` change a number by one
- `neg` turns the sign around
- A number that gets too large starts again from the bottom

---

A bit is 0 or 1. There is no minus sign in a register. How can a processor calculate with −5? The answer is one of the cleverest ideas in computing. And you have already used it.

---

## Part 1: The wrong idea first

We could take the highest bit as a sign: 0 for plus and 1 for minus. Then 5 would be `00000101` and −5 would be `10000101`. People have built such computers. They have two problems:

- There are two zeros, `00000000` and `10000000`.
- The adder gives wrong results. 5 + (−5) would be `10001010`, which is −10.

Every addition would first have to look at the signs, and then decide. We want an adder that doesn’t care.

---

## Part 2: The right idea

Remember the circle. If you stand on 0 and go one step back, you arrive at the largest number. In a byte that is 255, `11111111`. Let us simply say: **this place is −1.** One more step back is −2, and so on:

![Figure](img/WEEK020-FIG01.svg)

*The right half are the numbers from 0 to 127. The left half are the numbers below zero.*

This is called two’s complement. Nothing in the adder changes. −1 + 1 is `11111111` + `00000001`. The carry runs through all bits and out at the end. What stays is `00000000`. Correct! The adder thought that it calculated 255 + 1. It doesn’t matter what it thinks.

---

## Part 3: How to turn a number around

In chapter 6 you needed the number that you must add to subtract 23. You turned all bits around and added 1. That number **is** −23. Here it is with 5:

| **Step**             | **Bits**   | **Hex** |
| -------------------- | ---------- | ------- |
| 5                    | `00000101` | `05`    |
| turn all bits around | `11111010` | `FA`    |
| add 1                | `11111011` | `FB`    |

So −5 is `11111011`, or `FB`. The same steps bring you back: turn `FB` around, which gives `04`, add 1, and you have 5.

The processor has an instruction for it: `neg eax`.

> **Stop and predict**
>
> Which bits does −1 have in 32 bits? And −2? Write them in hex.
>
> My answer: \_\_\_\_\_\_\_\_

−1 is `FFFFFFFF`, and −2 is `FFFFFFFE`. If you see many `F` at the front of a number in a dump, it is probably a small number below zero.

---

## Part 4: The highest bit

Look at the circle again. All numbers below zero begin with a 1, and all others with a 0. So the highest bit tells you the sign, and it is called the sign bit. But it is not a mark that somebody put there. It has a value, like every other bit. In a byte with a sign, bit 7 is worth **−128**:

|                 |      |     |     |     |     |     |     |     |
| --------------- | ---- | --- | --- | --- | --- | --- | --- | --- |
| **place value** | −128 | 64  | 32  | 16  | 8   | 4   | 2   | 1   |
| **bit**         | 1    | 1   | 1   | 1   | 1   | 0   | 1   | 1   |

−128 + 64 + 32 + 16 + 8 + 2 + 1 = −5. It works with the same rule as every binary number: add the places that have a 1.

---

## Part 5: What fits

Half of all patterns are below zero, so the largest number is only half as large:

| **Bits** | **Without a sign**              | **With a sign**                     |
| -------- | ------------------------------- | ----------------------------------- |
| 8        | 0 to 255                        | −128 to 127                         |
| 16       | 0 to 65,535                     | −32,768 to 32,767                   |
| 32       | 0 to 4,294,967,295              | −2,147,483,648 to 2,147,483,647     |
| 64       | 0 to 18,446,744,073,709,551,615 | about ± 9.2 million million million |

There is one number more below zero than above, because 0 takes a place on the right side. That has a strange result. There is no +128 in a byte. So `neg` of −128 gives −128 again. Try it on paper.

A number without a sign is called unsigned, and one with a sign is called signed.

---

## Part 6: Who decides?

Let us ask the processor. This program shows the same register in two ways:

**`WEEK020/twins.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%08X  without sign %u  with sign %d", 10, 0        ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the same bits with and without a sign.
;
; @details The register does not know which one is meant.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Five:
  mov       ebx, 5                                              ; load 5
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the bits
  mov       r8d, ebx                                            ; load them again
  mov       r9d, ebx                                            ; and once more
  call      printf                                              ; show it
.main_Negative:
  neg       ebx                                                 ; turn 5 into -5
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the bits
  mov       r8d, ebx                                            ; load them again
  mov       r9d, ebx                                            ; and once more
  call      printf                                              ; show it
.main_Smallest:
  mov       ebx, 0x80000000                                     ; load only the highest bit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the bits
  mov       r8d, ebx                                            ; load them again
  mov       r9d, ebx                                            ; and once more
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
PS> nasm -f win64 twins.asm
PS> gcc twins.obj -o twins.exe
PS> .\twins.exe
00000005  without sign 5  with sign 5
FFFFFFFB  without sign 4294967291  with sign -5
80000000  without sign 2147483648  with sign -2147483648
```

`FFFFFFFB` is 4,294,967,291 and it is also −5. Both are right. The register holds 32 bits, and that is all it knows. **You decide** what they mean, by the instructions that you use:

| **What you do**                        | **unsigned** | **signed** |
| -------------------------------------- | ------------ | ---------- |
| add, subtract                          | `add`, `sub` | the same   |
| copy                                   | `mov`        | the same   |
| make a small number larger             | `movzx`      | `movsx`    |
| divide                                 | `div`        | `idiv`     |
| compare and jump, see chapter 22       | `ja`, `jb`   | `jg`, `jl` |
| move bits to the right, see chapter 21 | `shr`        | `sar`      |

This table is worth a mark in your book. If a program works with small numbers and goes crazy with numbers below zero, somebody took the wrong column.

---

## Part 7: From small to large

−5 in a byte is `FB`. Now you want it in a register with 32 bits. What should stand in the upper 24 bits?

**`WEEK020/widen.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Small:
  db        -5                                                  ; one byte with the bits FB
Text_Zero:
  db        "movzx  %08X  %d", 10, 0                            ; line for zeros
Text_Sign:
  db        "movsx  %08X  %d", 10, 0                            ; line for the sign

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fills the upper bits with zeros, and then with the sign.
;
; @details Only movsx keeps the value of a number below zero.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Zero:
  lea       rcx, [Text_Zero]                                    ; load address of the line
  movzx     edx, byte [Small]                                   ; fill up with zeros
  mov       r8d, edx                                            ; copy it
  call      printf                                              ; show it
.main_Sign:
  lea       rcx, [Text_Sign]                                    ; load address of the line
  movsx     edx, byte [Small]                                   ; fill up with the sign
  mov       r8d, edx                                            ; copy it
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 widen.asm
PS> gcc widen.obj -o widen.exe
PS> .\widen.exe
movzx  000000FB  251
movsx  FFFFFFFB  -5
```

`movzx` fills them with zeros. The result is `000000FB`, and that is 251. This is right for a number without a sign, and wrong for ours.

`movsx` copies the sign bit into all new places. The result is `FFFFFFFB`, −5. This is called sign extend.

Why is that right? In the byte the highest bit was worth −128. In a word the new highest bit is worth −32,768, and the bits below it are worth 16,384 and so on down to +128. Added up, these are again exactly −128. You can put as many copies of the sign in front as you like. The value never changes. With 5 it is the same: you put zeros in front.

For 32 to 64 bits there is a special name, `movsxd rax, ecx`.

> **Look deeper**
>
> Now you can understand a detail from chapter 14. `83` holds a number in one byte, and the processor sign-extends it to 32 bits. That is why it only works from −128 to 127. `add eax, 200` already needs the long form.
>
> It has a funny result: `add eax, 128` is long, but `sub eax, -128` does the same and is short.

### `movsx`: *move with sign extend*

Copies a small number into a larger register and fills the rest with copies of its highest bit. So the number keeps its value, even if it is below zero.

**`WEEK020/steps/movsx.asm`**

```nasm
  mov       cl, -5                                              ; a small number below zero
  movzx     eax, cl                                             ; make it large with zeros
  movsx     edx, cl                                             ; make it large with its sign
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**        | **What it does**                                             |
| -------- | --------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov cl, -5`    | It puts the number -5 into `cl`. The old number in `cl` is gone. No flag changes. |
| 31       | `movzx eax, cl` | It copies the number in `cl` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 32       | `movsx edx, cl` | It copies the number in `cl` (1 byte) into the larger register `edx`. The new upper bits become copies of the sign bit, so a number below zero stays the same number. No flag changes. |
| 33       | `ret`           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 20 movsx
```

|          |                 |                 |           |           |                  |
| -------- | --------------- | --------------- | --------- | --------- | ---------------- |
| **Step** | **Instruction** | **`cl`**<br>hex | **`eax`** | **`edx`** | **`edx`**<br>hex |
|          | at `main`       | `?`             | `?`       | `?`       | `?`              |
| 1        | `mov cl, -5`    | `0xFB`          | `?`       | `?`       | `?`              |
| 2        | `movzx eax, cl` | `0xFB`          | `251`     | `?`       | `?`              |
| 3        | `movsx edx, cl` | `0xFB`          | `251`     | `-5`      | `0xFFFFFFFB`     |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff75b4a1455 <main+5>:  movsx  edx,cl
(gdb) info registers cl eax edx
cl             0xfb                -5
eax            0xfb                251
edx            0x6ddd40            7200064
(gdb) stepi

(gdb) info registers cl eax edx
cl             0xfb                -5
eax            0xfb                251
edx            0xfffffffb          -5
```

**Look:** Both steps start with the same byte `0xFB`. `movzx` makes 251 out of it, which is wrong here. `movsx` puts ones in front, and −5 stays −5.

**In a game:** The places of a map are 16-bit numbers with a sign. The engine loads each of them with `movsx`.

### `sar`: *shift arithmetic right*

Moves all bits to the right. The place that becomes free at the left gets a copy of the sign. So it divides by 2, also below zero. With `sar eax, 3` it moves by three places at once and divides by 8.

**Flags it changes:** it sets some. They have a chapter of their own, chapter 17.

**`WEEK020/steps/sar.asm`**

```nasm
  mov       eax, -20                                            ; load a number below zero
  sar       eax, 1                                              ; divide by 2
  sar       eax, 1                                              ; divide by 2 again
  sar       eax, 1                                              ; and once more
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, -20` | It puts the number -20 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `sar eax, 1`   | It moves all bits of `eax` 1 place to the right. Copies of the sign bit come in at the left, so a number below zero stays below zero. That is the same as dividing by 2, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 32       | `sar eax, 1`   | It moves all bits of `eax` 1 place to the right. Copies of the sign bit come in at the left, so a number below zero stays below zero. That is the same as dividing by 2, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 33       | `sar eax, 1`   | It moves all bits of `eax` 1 place to the right. Copies of the sign bit come in at the left, so a number below zero stays below zero. That is the same as dividing by 2, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 20 sar
```

|          |                 |           |                  |
| -------- | --------------- | --------- | ---------------- |
| **Step** | **Instruction** | **`eax`** | **`eax`**<br>hex |
|          | at `main`       | `?`       | `?`              |
| 1        | `mov eax, -20`  | `-20`     | `0xFFFFFFEC`     |
| 2        | `sar eax, 1`    | `-10`     | `0xFFFFFFF6`     |
| 3        | `sar eax, 1`    | `-5`      | `0xFFFFFFFB`     |
| 4        | `sar eax, 1`    | `-3`      | `0xFFFFFFFD`     |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff65f941455 <main+5>:  sar    eax,1
(gdb) info registers eax
eax            0xffffffec          -20
(gdb) stepi

(gdb) info registers eax
eax            0xfffffff6          -10
```

**Look:** −20, −10, −5. And then −3, not −2! `sar` always rounds **down**, and down from −2.5 is −3. In chapter 21 you meet its sister `shr`, which puts a 0 there.

**In a game:** Halving a speed that may point to the left.

---

## Part 8: The code of this lesson

**`WEEK020/widen.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Small:
  db        -5                                                  ; one byte with the bits FB
Text_Zero:
  db        "movzx  %08X  %d", 10, 0                            ; line for zeros
Text_Sign:
  db        "movsx  %08X  %d", 10, 0                            ; line for the sign

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fills the upper bits with zeros, and then with the sign.
;
; @details Only movsx keeps the value of a number below zero.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Zero:
  lea       rcx, [Text_Zero]                                    ; load address of the line
  movzx     edx, byte [Small]                                   ; fill up with zeros
  mov       r8d, edx                                            ; copy it
  call      printf                                              ; show it
.main_Sign:
  lea       rcx, [Text_Sign]                                    ; load address of the line
  movsx     edx, byte [Small]                                   ; fill up with the sign
  mov       r8d, edx                                            ; copy it
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

`db -5` puts the byte `FB` into memory. NASM did the turning around for you. In chapter 19 we will talk about the square brackets.

> **Try it**
>
> 1. Change the −5 to −1, then to 5, then to 127 and 128. When do both lines show the same number? And why does 128 become a number below zero in the second line?
> 2. Turn −100 into a byte on paper. Check it with the program.

---

## Part 9: Common mistakes

- **Loading a signed byte with `movzx`.** −5 becomes 251.
- **“The first bit is a minus sign.”** It is a place with a value below zero.
- **Forgetting that the numbers are only half as large.** 200 does not fit into a signed byte.

See every line of the programs of this chapter at work in [WEEK020a.md](WEEK020a.md).

---

## Part 10: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Turn them around

Write each number as one byte, in hex.

| **Number** | **Byte** |
| ---------- | -------- |
| −1         |          |
| −2         |          |
| −10        |          |
| −64        |          |
| −127       |          |

### 2. Read them in two ways

| **Byte** | **Without a sign** | **With a sign** |
| -------- | ------------------ | --------------- |
| `80`     |                    |                 |
| `7F`     |                    |                 |
| `C8`     |                    |                 |
| `E0`     |                    |                 |

### 3. Fill the gaps

A temperature of −7 lies in one byte. It gets 20 degrees warmer.

```nasm
mov       cl, -7                    ; load the temperature
_____     eax, _____                ; widen it and keep the sign
_____       eax, 20                 ; it gets 20 degrees warmer
ret                                 ; return to Windows
```

### 4. Trace it

Write the numbers in decimal. `al` belongs to `eax`.

|     | **After this line** | **`al`** | **`ecx`** | **`edx`** | **`eax`** |
| --- | ------------------- | -------- | --------- | --------- | --------- |
| 1   | `mov al, -3`        |          |           |           |           |
| 2   | `movzx ecx, al`     |          |           |           |           |
| 3   | `movsx edx, al`     |          |           |           |           |
| 4   | `neg edx`           |          |           |           |           |
| 5   | `mov eax, ecx`      |          |           |           |           |
| 6   | `sub eax, edx`      |          |           |           |           |

In the column `eax` the first lines are not known, because only `al` was written. Put a question mark there.

### 5. Be the repair shop

Two things stand at the places 10 and 30. The program should give the distance, 20. It gives 4,294,967,256. Which number with a sign is that? Which two lines must change their places?

**`WEEK020/broken.asm`**

```nasm
  mov       eax, 10                                             ; load the first place
  mov       ecx, 30                                             ; load the second place
  neg       eax                                                 ; turn the sign around
  sub       eax, ecx                                            ; subtract the second place
  ret                                                           ; return to Windows
```

### 6. A cold night

Write `warm.asm`. A byte holds −12 degrees. In each of the next two hours it gets 9 degrees warmer. Give the temperature to Windows.

### 7. For the game

A ball flies to the left. It begins at place 100, and its speed is −8. After three pictures it hits a wall and flies back for two pictures. Write `bounce.asm`. You need only one kind of instruction to move the ball in both directions, and one single instruction for the wall.

And one for paper: in a map file the place of a corner has 16 bits with a sign. In the dump you see the bytes `C0 FE`. Which place is it?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 11: Review

1. What is −3 in 8 bits? Write it in binary and in hex.
2. Which number is the signed byte `11110000`?
3. Which numbers fit into 16 bits with a sign?
4. Why does the processor need no special `add` for numbers below zero?
5. You read a temperature of −7 from one byte. Which instruction do you use?
6. What does `neg` do with 0?
7. *Chapter 15:* What does `sub eax, ecx` change?
8. *Chapter 13:* `rax` is all ones. What is it after `mov al, 0`?
9. *Chapter 8:* How does −2 lie in memory as a dword?

---

## Part 12: The Programs of This Week

All programs of this chapter lie in the folder `WEEK020`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK020
```

| Program | What it does |
| --- | --- |
| [bounce.asm](bounce.asm) | Solution: a ball that turns around at a wall. *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |
| [twins.asm](twins.asm) | Shows that one row of bits can be two numbers. |
| [warm.asm](warm.asm) | Solution: a cold night and a warm morning. *(solution of an exercise)* |
| [widen.asm](widen.asm) | Moves a small number into a large register in two ways. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 bounce.asm
PS> gcc bounce.obj -o bounce.exe
PS> .\bounce.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK020a.md](WEEK020a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [16-negative.pdf](../textbook/steps/16-negative.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. To turn a number around, invert all bits and add 1.
2. The highest bit of a negative number is 1.
3. The same bits can mean two numbers, and you decide.
4. `movsx` copies the sign into the new bits.
5. `movzx` fills the new bits with zeros.

---

## Glossary

|                      |                                                              |
| -------------------- | ------------------------------------------------------------ |
| **two’s complement** | The way to store numbers below zero. The highest place has a value below zero. |
| **signed, unsigned** | With a sign and without a sign.                              |
| **sign bit**         | The highest bit. It is 1 for numbers below zero.             |
| **sign extend**      | To fill new places with copies of the sign bit.              |
| **`movsx`**          | Copies a small number into a large register and keeps its sign. |

---

## Additional Resources

- [Slides of this week](WEEK020-SLIDES.pdf)
- [Every step in GDB](WEEK020a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/16-negative.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 19](../WEEK019/WEEK019.md) | [All weeks](../README.md#syllabus) | [Week 21](../WEEK021/WEEK021.md)
