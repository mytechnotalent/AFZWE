# Week 29: Bits: Shifts and Several Things in One Number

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

- Take single bits out of a number and put them in
- Use masks
- Multiply and divide with shifts
- Store several small things in one number

This week belongs to **Chapter 21: Bits: and, or, xor, not and shifts** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 28

Last week was about *Bits: and, or, xor, not and Masks*. You should be able to explain these sentences in your own words:

- and keeps bits, or sets bits, xor turns bits around
- A mask says which bits you mean
- xor of a register with itself makes 0
- One byte can hold eight switches

---

## Part 1: Shifts

A shift moves all bits to the side:

|                |     |     |     |     |     |     |     |     |
| -------------- | --- | --- | --- | --- | --- | --- | --- | --- |
| 42             | 0   | 0   | 1   | 0   | 1   | 0   | 1   | 0   |
| `shl` by 1: 84 | 0   | 1   | 0   | 1   | 0   | 1   | 0   | 0   |
| `shr` by 1: 21 | 0   | 0   | 0   | 1   | 0   | 1   | 0   | 1   |

`shl eax, 1` moves to the left. A 0 comes in at the right, and the highest bit falls out. `shr eax, 1` moves to the right. A 0 comes in at the left, and the lowest bit falls out. The last bit that falls out goes into the carry flag.

You already know what a move to the left does with a number. Each place is worth twice as much as the one to its right. So **`shl` by 1 doubles a number**, `shl` by 2 multiplies by 4, by 3 it multiplies by 8. And **`shr` by 1 halves it**. What is left over falls out:

| **Instruction** | **The same as** | **42 becomes**    |
| --------------- | --------------- | ----------------- |
| `shl eax, 1`    | × 2             | 84                |
| `shl eax, 4`    | × 16            | 672               |
| `shr eax, 1`    | ÷ 2             | 21                |
| `shr eax, 2`    | ÷ 4             | 10, and 2 is lost |

A shift takes one beat. The division that it replaces takes ten or more.

What about numbers below zero? `shr` brings in a 0 at the left, and so −8 becomes a huge number above zero. For signed numbers there is `sar`. It brings in copies of the sign bit. −8 shifted by 1 is then −4.

> **Watch out**
>
> `sar` always rounds down, `idiv` rounds toward zero. −7 shifted by 1 is −4, but −7 divided by 2 is −3. Both are “half of −7”. You must know which one you want.

If the number of places is not fixed, it must be in `cl`: `shl eax, cl`. No other register is possible. The processor only looks at the lowest five bits of `cl`, so a shift by 32 is a shift by 0.

There are also `rol` and `ror`. They **rotate**: what falls out at one end comes in at the other one.

### `shl`: *shift left*

Moves all bits to the left. At the right zeros come in. Each place doubles the number, so `shl eax, 3` multiplies by 8.

**Flags it changes:** CF gets the last bit that falls out. ZF and SF show the result.

![Figure](img/WEEK029-FIG01.svg)

**`WEEK029/steps/shl.asm`**

```nasm
  mov       eax, 0b00000101                                     ; 5
  shl       eax, 1                                              ; move by 1 place
  shl       eax, 3                                              ; move by 3 places
  shl       eax, 26                                             ; push the highest bit out
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**              | **What it does**                                             |
| -------- | --------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 0b00000101` | It puts the number `0b00000101` into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `shl eax, 1`          | It moves all bits of `eax` 1 place to the left. Zeros come in at the right. That is the same as multiplying by 2. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 32       | `shl eax, 3`          | It moves all bits of `eax` 3 places to the left. Zeros come in at the right. That is the same as multiplying by 8. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 33       | `shl eax, 26`         | It moves all bits of `eax` 26 places to the left. Zeros come in at the right. That is the same as multiplying by 67108864. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 34       | `ret`                 | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 29 shl
```

|          |                       |                     |              |          |          |
| -------- | --------------------- | ------------------- | ------------ | -------- | -------- |
| **Step** | **Instruction**       | **`eax`**<br>binary | **`eax`**    | **`CF`** | **`ZF`** |
|          | at `main`             | `?`                 | `?`          | `?`      | `?`      |
| 1        | `mov eax, 0b00000101` | `00000101`          | `5`          | `?`      | `?`      |
| 2        | `shl eax, 1`          | `00001010`          | `10`         | `0`      | `0`      |
| 3        | `shl eax, 3`          | `01010000`          | `80`         | `0`      | `0`      |
| 4        | `shl eax, 26`         | `00000000`          | `1073741824` | `1`      | `0`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7fba01455 <main+5>:  shl    eax,1
(gdb) info registers eax eflags
eax            0x5                 5
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers eax eflags
eax            0xa                 10
eflags         0x206               [ PF IF ]
```

**Look:** Step 2 makes 10 out of 5, and step 3 makes 80 out of 10. Watch how the pattern `101` walks to the left. In step 4 the upper `1` falls out at the left and lands in CF. The other one stops at bit 30, so the number is not 0.

**In a game:** Multiplying by 2, 4, 8, 16 … in the shortest time, and packing colors into one number.

### `shr`: *shift right*

Moves all bits to the right. At the left zeros come in. Each place halves the number, and the rest is lost. It is made for numbers without a sign. For numbers with a sign take `sar`.

**Flags it changes:** CF gets the last bit that falls out. ZF and SF show the result.

![Figure](img/WEEK029-FIG02.svg)

**`WEEK029/steps/shr.asm`**

```nasm
  mov       eax, 13                                             ; binary 1101
  shr       eax, 1                                              ; move by 1 place
  shr       eax, 1                                              ; move by 1 place
  shr       eax, 2                                              ; move by 2 places
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**       | **What it does**                                             |
| -------- | -------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `mov eax, 13`  | It puts the number 13 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `shr eax, 1`   | It moves all bits of `eax` 1 place to the right. Zeros come in at the left. That is the same as dividing by 2, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 32       | `shr eax, 1`   | It moves all bits of `eax` 1 place to the right. Zeros come in at the left. That is the same as dividing by 2, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 33       | `shr eax, 2`   | It moves all bits of `eax` 2 places to the right. Zeros come in at the left. That is the same as dividing by 4, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 34       | `ret`          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 29 shr
```

|          |                 |                     |           |          |          |
| -------- | --------------- | ------------------- | --------- | -------- | -------- |
| **Step** | **Instruction** | **`eax`**<br>binary | **`eax`** | **`CF`** | **`ZF`** |
|          | at `main`       | `?`                 | `?`       | `?`      | `?`      |
| 1        | `mov eax, 13`   | `00001101`          | `13`      | `?`      | `?`      |
| 2        | `shr eax, 1`    | `00000110`          | `6`       | `1`      | `0`      |
| 3        | `shr eax, 1`    | `00000011`          | `3`       | `0`      | `0`      |
| 4        | `shr eax, 2`    | `00000000`          | `0`       | `1`      | `1`      |

Step 2 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff71b701455 <main+5>:  shr    eax,1
(gdb) info registers eax eflags
eax            0xd                 13
eflags         0x206               [ PF IF ]
(gdb) stepi

(gdb) info registers eax eflags
eax            0x6                 6
eflags         0x207               [ CF PF IF ]
```

**Look:** 13 / 2 = 6, and the 1 that is left over falls into CF. 6 / 2 = 3, and CF is 0, because 6 is even. In step 4 nothing remains.

**In a game:** Dividing by 2, 4, 8 …, and taking a color out of a pixel.

### `rol and ror`: *rotate left*

Moves all bits to the left like `shl`. But the bit that falls out at the left comes in again at the right. Nothing is lost. `ror` does the same to the right.

**Flags it changes:** CF gets the bit that went around. ZF and SF stay as they were.

**`WEEK029/steps/rol.asm`**

```nasm
  xor       eax, eax                                            ; clear eax and the flags
  mov       al, 0b10010000                                      ; the highest bit is on
  rol       al, 1                                               ; rotate left by 1 place
  rol       al, 1                                               ; once more
  ror       al, 2                                               ; rotate right by 2 places
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**             | **What it does**                                             |
| -------- | -------------------- | ------------------------------------------------------------ |
| 29       | `.main_Steps:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Steps`. |
| 30       | `xor eax, eax`       | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 31       | `mov al, 0b10010000` | It puts the number `0b10010000` into `al`. The old number in `al` is gone. No flag changes. |
| 32       | `rol al, 1`          | It moves all bits of `al` 1 place to the left. What falls out at the left comes in again at the right. CF gets the last bit that fell out. |
| 33       | `rol al, 1`          | It moves all bits of `al` 1 place to the left. What falls out at the left comes in again at the right. CF gets the last bit that fell out. |
| 34       | `ror al, 2`          | It moves all bits of `al` 2 places to the right. What falls out at the right comes in again at the left. CF gets the last bit that fell out. |
| 35       | `ret`                | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

**Now in `gdb`.** Go to the folder `C:\AFZWE`, and open it with this line. Then type `stepi` for each step, and compare:

```powershell
PS> .\step.ps1 29 rol
```

|          |                      |                    |          |
| -------- | -------------------- | ------------------ | -------- |
| **Step** | **Instruction**      | **`al`**<br>binary | **`CF`** |
|          | at `main`            | `?`                | `?`      |
| 1        | `xor eax, eax`       | `00000000`         | `0`      |
| 2        | `mov al, 0b10010000` | `10010000`         | `0`      |
| 3        | `rol al, 1`          | `00100001`         | `1`      |
| 4        | `rol al, 1`          | `01000010`         | `0`      |
| 5        | `ror al, 2`          | `10010000`         | `1`      |

Step 3 in `gdb`:

```text
(gdb) x/i $rip
=> 0x7ff7049d1454 <main+4>:  rol    al,1
(gdb) info registers al eflags
al             0x90                -112
eflags         0x246               [ PF ZF IF ]
(gdb) stepi

(gdb) info registers al eflags
al             0x21                33
eflags         0xa47               [ CF PF ZF IF OF ]
```

**Look:** In step 3 the 1 leaves at the left and appears at the right. `shl` would have put a 0 there. Two places to the right in step 5 bring back the old number.

**In a game:** Random numbers and checksums, because they must mix bits without losing any.

---

## Part 2: Several things in one number

A color has three parts with 8 bits each. Together they fit into one dword:

![Figure](img/WEEK029-FIG03.svg)

*The green of the letters FV as one number.*

**Packing** means: shift to make room, and `or` to put something in.

**Unpacking** means: shift the part to the right end, and `and` to remove everything else.

| **Instruction** | **edx**  | **What it does**                    |
| --------------- | -------- | ----------------------------------- |
| `mov edx, ebx`  | `3DFF8B` | copy the color                      |
| `shr edx, 8`    | `003DFF` | blue falls out, green is at the end |
| `and edx, 0xFF` | `0000FF` | red is removed                      |

These two moves are everywhere: in pictures, in sound, in the files of the game and in the bytes of instructions. In chapter 14 you did it by eye.

---

## Part 3: The code of this lesson

**`WEEK029/color.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

RED                           equ 0x3D                          ; how much red
GREEN                         equ 0xFF                          ; how much green
BLUE                          equ 0x8B                          ; how much blue

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Color:
  db        "color %06X", 10, 0                                 ; line for the whole color
Text_Green:
  db        "green %02X", 10, 0                                 ; line for one part
Text_Dark:
  db        "dark  %06X", 10, 0                                 ; line for the darker color

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Packs three bytes into one number.
;
; @details Shifts move the parts, or joins them, and and takes one out.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Pack:
  mov       ebx, RED                                            ; load red
  shl       ebx, 8                                              ; make room for green
  or        ebx, GREEN                                          ; put green in
  shl       ebx, 8                                              ; make room for blue
  or        ebx, BLUE                                           ; put blue in
  lea       rcx, [Text_Color]                                   ; load address of the line
  mov       edx, ebx                                            ; load the color
  call      printf                                              ; show it
.main_Unpack:
  lea       rcx, [Text_Green]                                   ; load address of the line
  mov       edx, ebx                                            ; copy the color
  shr       edx, 8                                              ; move green to the right
  and       edx, 0xFF                                           ; keep only green
  call      printf                                              ; show it
.main_Dark:
  lea       rcx, [Text_Dark]                                    ; load address of the line
  mov       edx, ebx                                            ; copy the color
  shr       edx, 1                                              ; halve everything
  and       edx, 0x7F7F7F                                       ; remove bits from the neighbor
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
> - `call`: goes to a function (chapter 25)
> - `pop`: takes a number from the stack (chapter 24)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 color.asm
PS> gcc color.obj -o color.exe
PS> .\color.exe
color 3DFF8B
green FF
dark  1E7F45
```

The last part is a trick. It makes a color half as bright, all three parts at the same time. A shift by 1 halves everything. But the lowest bit of red falls into green, and the lowest bit of green falls into blue. There it would be worth 128. The mask `7F7F7F` has a 0 at exactly these places and removes them.

One calculation instead of three. In chapter 44 you will meet instructions that are made for such work.

> **Try it**
>
> 1. Take red and blue out of the color, too.
> 2. Write `pack.asm`: it puts a date into 16 bits. The day needs 5 bits, the month 4, and the year since 2000 needs 7. Take the month out again. Files on Windows and in ZIP archives really store dates like this.
> 3. How can you find out with one `test` if a number is even?

---

## Part 4: Common mistakes

- **`and` and `or` mixed up.** `and` clears, `or` sets.
- **`add` instead of `or`.** It goes wrong if the bit is already set.
- **Forgetting the mask after a shift.** The neighbors are still there.
- **`shr` for signed numbers.** Use `sar`.

See every line of the programs of this chapter at work in [WEEK029a.md](WEEK029a.md).

---

## Part 5: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Calculate with bits

a is `10110110` and b is `00111100`.

| **Calculation** | **Binary** | **Hex** |
| --------------- | ---------- | ------- |
| a and b         |            |         |
| a or b          |            |         |
| a xor b         |            |         |
| not a           |            |         |

### 2. Choose the mask

| **What you want to do with `eax`** | **Instruction** |
| ---------------------------------- | --------------- |
| set bit 3                          |                 |
| clear bits 0 and 1                 |                 |
| keep only bits 4 to 7              |                 |
| turn bit 7 around                  |                 |
| ask if bit 5 is set                |                 |

### 3. Put the lines in order

5 should be the upper group of four bits, and 10 the lower one.

```nasm
[  ]  or        eax, 10
[  ]  mov       eax, 5
[  ]  shl       eax, 4
```

### 4. Fill the gaps

The program takes the middle digit, `C`, out of `0x7C5`.

```nasm
mov       eax, 0x7C5                ; load the number
_____       eax, _____              ; move the digit to the right end
and       eax, _____                ; keep only four bits
ret                                 ; return to Windows
```

### 5. Trace it

Write the numbers in binary.

|     | **After this line** | **`eax`** | **`ecx`** |
| --- | ------------------- | --------- | --------- |
| 1   | `mov eax, 0b1101`   |           |           |
| 2   | `shl eax, 2`        |           |           |
| 3   | `or eax, 3`         |           |           |
| 4   | `mov ecx, eax`      |           |           |
| 5   | `and ecx, 0x0F`     |           |           |
| 6   | `xor eax, ecx`      |           |           |
| 7   | `shr eax, 4`        |           |           |

### 6. Be the repair shop

The tile of a map begins at a place that can be divided by 64. The program should round 200 down to 192. It gives 8.

**`WEEK029/broken.asm`**

```nasm
  mov       eax, 200                                            ; load the place
  and       eax, 63                                             ; round it down
  ret                                                           ; return to Windows
```

8 is not nonsense. What does it tell you about the player and the tile?

### 7. Three switches

Write `switches.asm`. Begin with 0. Turn on the bits 0, 2 and 5, and then turn bit 2 around. Which number do you expect?

### 8. For the game

In a WAD every line of a map has a number with flags. Bit 0 says: nobody may pass. Bit 2 says: there is a room on both sides. A player can walk through a line only if bit 2 is set **and** bit 0 is clear. Write `passable.asm`. It gives 1 for the line `0b0100_0100`. Test it with `0b0101` and with `0b0001`, too. One `and` and one `cmp` are enough.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 6: Review

1. Which instruction clears the lowest bit of `ecx`? Write it with its mask.
2. What is `0xF0 and 0x3C`? Do it in binary.
3. How do you multiply `eax` by 32 without `imul`?
4. What is the difference between `test` and `and`?
5. `eax` is `0x12345678`. How do you get `0x34`?
6. What does `xor eax, eax` do, explained with single bits?
7. *Chapter 5:* Which gate is a door that a second wire can close?
8. *Chapter 20:* How do you find out if a number is even with a division?
9. *Chapter 17:* Which flag does `test` set if no bit was common?

---

## Part 7: The Programs of This Week

All programs of this chapter lie in the folder `WEEK029`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK029
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [color.asm](color.asm) | Puts a color together and takes it apart again. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [gaps.asm](gaps.asm) | Exercise: this program has gaps in the book. *(solution of an exercise)* |
| [keys.asm](keys.asm) | Keeps the keys of a player in single bits. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [pack.asm](pack.asm) | Solution: puts a day, a month and a year into 16 bits. *(solution of an exercise)* |
| [passable.asm](passable.asm) | Solution: may a player walk through this line of a map? *(solution of an exercise)* |
| [switches.asm](switches.asm) | Solution: sets, turns and clears single bits. *(solution of an exercise)* |
| [trace.asm](trace.asm) | Exercise: trace this program on paper. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK029a.md](WEEK029a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [21-bits.pdf](../textbook/steps/21-bits.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A shift to the left by one place doubles a number.
2. A shift to the right halves it.
3. sar keeps the sign, shr does not.
4. Colors and tiles can share one register.

---

## Glossary

|                        |                                                              |
| ---------------------- | ------------------------------------------------------------ |
| **mask**               | A number that chooses bits of another one.                   |
| **to set, to clear**   | To make a bit 1, to make it 0.                               |
| **`test`**             | Calculates AND and keeps only the flags.                     |
| **shift**              | Moves all bits to the side.                                  |
| **`sar`**              | Shifts to the right and keeps the sign.                      |
| **to pack, to unpack** | To put several small things into one number, and to take them out. |

This is the end of Part 2. You can calculate, use memory, look into a running program and work with single bits. But all your programs still run straight from top to bottom. In Part 3 they will learn to decide.

---

## Additional Resources

- [Slides of this week](WEEK029-SLIDES.pdf)
- [Every step in GDB](WEEK029a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/21-bits.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 28](../WEEK028/WEEK028.md) | [All weeks](../README.md#syllabus) | [Week 30](../WEEK030/WEEK030.md)
